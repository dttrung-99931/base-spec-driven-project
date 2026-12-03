import 'package:flutter_getx_base/core/error/exceptions/no_internet.dart';
import 'package:flutter_getx_base/core/utils/log.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import 'error_report_service.dart';

class ExceptionHandler {
  static void handleAsyncError(Object exception, [StackTrace? stackTrace]) {
    logd('Async Error: ${exception.toString()} ${stackTrace.toString()}');
    handleError(exception, stackTrace);
  }

  static void handleSyncError(FlutterErrorDetails details) {
    logd(
        'Sync Error: ${details.exception.toString()} ${details.stack.toString()}');
    reportError(details.exception);
  }

  static void handleError(Object exception, [StackTrace? stackTrace]) {
    if (exception is NoInternetException) {
      logd('No internet exception');
    } else {
      logd('Unknown exception $exception');
    }
    reportError(exception, stackTrace);
  }

  static void reportError(Object exception, [StackTrace? stackTrace]) {
    try {
      final errorReportService = Get.find<ErrorReportService>();
      errorReportService.reportError(
          exception.toString(), stackTrace.toString());
    } catch (e) {
      loge(e.toString());
    }
  }

  static Widget errorWidgetBuilder(FlutterErrorDetails details) {
    return const Text('Something went wrong.');
  }
}
