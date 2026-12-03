import 'package:flutter_getx_base/core/error/app_error.dart';

class NetworkError extends AppError {
  NetworkError() : super(message: 'Network error');
}
