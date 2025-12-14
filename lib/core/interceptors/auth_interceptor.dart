import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  // Token storage - bisa diganti dengan SharedPreferences atau secure storage
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_token != null) {
      options.headers['Authorization'] = 'Bearer $_token';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 unauthorized - bisa logout user atau refresh token
    if (err.response?.statusCode == 401) {
      // Clear token
      _token = null;
      // Bisa dispatch event untuk logout atau refresh token
    }
    super.onError(err, handler);
  }
}

