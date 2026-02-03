import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

// Dio configuration class
class DioConfig {
  // Private constructor to prevent instantiation
  DioConfig._();

  // Connection timeout duration (30 seconds)
  static final Duration _timeout = Duration(seconds: 30);

  // Function to create and configure Dio instance
  static Dio getDio() {
    Dio dio = Dio()
    // Base URL
      ..options.baseUrl = ApiConstants.baseUrl
    // Connection timeout
      ..options.connectTimeout = _timeout
    // Receive timeout
      ..options.receiveTimeout = _timeout
    // Content type
      ..options.contentType = Headers.jsonContentType
    // Response type
      ..options.responseType = ResponseType.json
    // Add interceptors for request/response handling
      ..interceptors.addAll([
        AuthInterceptor(), // For token management
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
        ), // For logging details
      ]);

    return dio;
  }
}

// Interceptor for authentication token
class AuthInterceptor extends InterceptorsWrapper {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add token if available
    // You can save token in SharedPreferences or SecureStorage
    String token = ''; // Add your token here if available

    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Continue with the request
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle errors
    print('Error occurred: ${err.message}');
    handler.next(err);
  }
}