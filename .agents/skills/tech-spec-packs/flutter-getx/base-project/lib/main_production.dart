import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_getx_base/config/app_config.dart';

import 'app.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await configProduction();
  await startApp();
  FlutterNativeSplash.remove();
}

Future<void> configProduction() async {
  AppConfig.set(apiUrl: '', flavor: AppFlavor.production);
}
