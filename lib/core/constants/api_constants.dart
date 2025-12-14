class ApiConstants {
  // Base URL - ganti dengan URL API Anda
  static const String baseUrl = 'https://api.example.com';
  
  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  
  // Timeout
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  
  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';
}

