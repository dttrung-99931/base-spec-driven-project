#!/usr/bin/env dart
// Validates specs/plans/*/tasks_tracking.json against SPEC ACs from spec_path.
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

    final listFile = File('${entity.path}/tasks_tracking.json');
    if (!listFile.existsSync()) {
      errors.add('$name: missing tasks_tracking.json');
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

    // Resolve SPEC via spec_path (feature pack or historical plan SPEC).
    final specPathRel = data['spec_path'] as String?;
    File? specFile;
    if (specPathRel != null && specPathRel.isNotEmpty) {
      final candidate = File('${root.path}/$specPathRel');
      if (candidate.existsSync()) {
        specFile = candidate;
      } else {
        errors.add('$featureId: spec_path "$specPathRel" not found');
      }
    } else {
      final local = File('${entity.path}/SPEC.md');
      if (local.existsSync()) {
        specFile = local;
      } else {
        errors.add('$featureId: missing spec_path and no local SPEC.md');
      }
    }

    final acIds = <String>{};
    if (specFile != null) {
      final specText = specFile.readAsStringSync();
      acIds.addAll(
        RegExp(r'\*\*AC-(\d+)\*\*|AC-(\d+)')
            .allMatches(specText)
            .map((m) => 'AC-${m.group(1) ?? m.group(2)}'),
      );
    }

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

      if (specFile != null) {
        final refs = (task['acceptance_ref'] as List?)?.cast<String>() ?? [];
        for (final ref in refs) {
          if (!acIds.contains(ref)) {
            errors.add(
              '$featureId/$id: acceptance_ref "$ref" not found in SPEC '
              '(${specPathRel ?? 'local SPEC.md'})',
            );
          }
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
          errors.add(
            '$featureId/$id: verified + requires_screenshot but proof empty',
          );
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
