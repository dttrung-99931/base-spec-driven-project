#!/usr/bin/env dart
// Validates specs/plans/*/feature_list.json against SPEC.md AC refs.
// Skips specs/plans/_template/.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final root = Directory.current;
  final plansDir = Directory('${root.path}/specs/plans');
  if (!plansDir.existsSync()) {
    stderr.writeln('OK: no specs/plans directory yet');
    exit(0);
  }

  final errors = <String>[];
  var featuresChecked = 0;

  for (final entity in plansDir.listSync()) {
    if (entity is! Directory) continue;
    final name = entity.uri.pathSegments
        .where((s) => s.isNotEmpty)
        .last;
    if (name == '_template') continue;

    final listFile = File('${entity.path}/feature_list.json');
    final specFile = File('${entity.path}/SPEC.md');
    if (!listFile.existsSync()) {
      errors.add('$name: missing feature_list.json');
      continue;
    }
    if (!specFile.existsSync()) {
      errors.add('$name: missing SPEC.md');
      continue;
    }

    featuresChecked++;
    late final Map<String, dynamic> data;
    try {
      data = jsonDecode(listFile.readAsStringSync()) as Map<String, dynamic>;
    } catch (e) {
      errors.add('$name: invalid JSON ($e)');
      continue;
    }

    final featureId = data['feature_id'] as String? ?? name;
    final tasks = (data['tasks'] as List?) ?? const [];
    final specText = specFile.readAsStringSync();
    final acIds = RegExp(r'\*\*AC-(\d+)\*\*|AC-(\d+)')
        .allMatches(specText)
        .map((m) => 'AC-${m.group(1) ?? m.group(2)}')
        .toSet();

    final byId = <String, Map<String, dynamic>>{};
    var inProgress = 0;

    for (final raw in tasks) {
      final task = raw as Map<String, dynamic>;
      final id = task['id'] as String? ?? '?';
      byId[id] = task;
      final status = task['status'] as String? ?? 'todo';
      if (status == 'in_progress') inProgress++;

      final allowed = {'todo', 'in_progress', 'verified', 'blocked'};
      if (!allowed.contains(status)) {
        errors.add('$featureId/$id: invalid status "$status"');
      }

      final dependsOn = (task['depends_on'] as List?)?.cast<String>() ?? [];
      for (final dep in dependsOn) {
        if (!byId.containsKey(dep) &&
            !tasks.any((t) => (t as Map)['id'] == dep)) {
          errors.add('$featureId/$id: depends_on missing task "$dep"');
        }
      }

      final refs = (task['acceptance_ref'] as List?)?.cast<String>() ?? [];
      for (final ref in refs) {
        if (!acIds.contains(ref)) {
          errors.add('$featureId/$id: acceptance_ref "$ref" not found in SPEC.md');
        }
      }

      if (status == 'verified') {
        final notes = (task['notes'] as String?)?.trim() ?? '';
        final proof = (task['proof'] as List?) ?? const [];
        final needsShot = task['requires_screenshot'] == true;
        if (notes.isEmpty) {
          errors.add('$featureId/$id: verified but notes empty');
        }
        if (needsShot && proof.isEmpty) {
          errors.add('$featureId/$id: verified + requires_screenshot but proof empty');
        }
      }

      final tier = task['tier'];
      if (tier is! int || tier < 0 || tier > 3) {
        errors.add('$featureId/$id: tier must be int 0..3');
      }
    }

    // Second pass: depends_on verified when current is in_progress or verified
    for (final raw in tasks) {
      final task = raw as Map<String, dynamic>;
      final id = task['id'] as String? ?? '?';
      final status = task['status'] as String? ?? 'todo';
      if (status != 'in_progress' && status != 'verified') continue;
      final dependsOn = (task['depends_on'] as List?)?.cast<String>() ?? [];
      for (final dep in dependsOn) {
        final depTask = byId[dep];
        if (depTask == null) continue;
        final depStatus = depTask['status'] as String? ?? 'todo';
        if (depStatus != 'verified') {
          errors.add(
            '$featureId/$id: depends_on $dep is "$depStatus" (need verified)',
          );
        }
      }
    }

    if (inProgress > 1) {
      errors.add('$featureId: more than one task in_progress (WIP=1)');
    }
  }

  if (errors.isEmpty) {
    stdout.writeln(
      'check_specs: OK ($featuresChecked plan(s); template skipped)',
    );
    exit(0);
  }

  stderr.writeln('check_specs: FAILED');
  for (final e in errors) {
    stderr.writeln('  - $e');
  }
  exit(1);
}
