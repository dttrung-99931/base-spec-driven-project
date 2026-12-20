import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/app.dart';

/// Pumps the whole app at a phone size and returns the key to capture it.
///
/// Mobile-layout backup when no emulator is online (see the autowork skill).
/// Run on the Mac with `fvm flutter test <file> -d macos`. The size override
/// changes the layout only; the real window is not redrawn, so capture the
/// render tree with [saveRenderPng], not the window.
Future<GlobalKey> pumpMobileApp(
  WidgetTester tester, {
  Size size = const Size(420, 820),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(key: key, child: const App(isResponsiveEnabled: false)),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle(const Duration(seconds: 1));
  return key;
}

/// Writes the boundary behind [key] to a PNG and prints `RENDER_PNG <path>`.
///
/// The sandboxed macOS app can only write inside its own container, so the file
/// lands in the app's temp dir; copy it to `artifacts/proofs/...` from the shell.
Future<String> saveRenderPng(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  final path = '${Directory.systemTemp.path}/$name.png';
  File(path).writeAsBytesSync(bytes!);
  // ignore: avoid_print
  print('RENDER_PNG $path');
  return path;
}
