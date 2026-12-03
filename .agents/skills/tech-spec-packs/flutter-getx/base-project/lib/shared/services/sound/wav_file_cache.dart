import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Copies a bundled asset to a temp `.wav` file for DeviceFileSource playback.
Future<String> cacheWavAssetAsFile(
  String asset, {
  Map<String, String>? cache,
}) async {
  final cached = cache?[asset];
  if (cached != null && await File(cached).exists()) return cached;

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/planner_${asset.replaceAll('/', '_')}');
  final data = await rootBundle.load('assets/$asset');
  await file.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    flush: true,
  );
  cache?[asset] = file.path;
  return file.path;
}
