/// Web has no dart:io file cache — callers should use AssetSource instead.
Future<String> cacheWavAssetAsFile(
  String asset, {
  Map<String, String>? cache,
}) async {
  throw UnsupportedError('Wav file cache is not available on web');
}
