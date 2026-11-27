import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();
  
  // If using Android Emulator, use 10.0.2.2
  // If using Web/iOS, use localhost or 127.0.0.1
  final String baseUrl = 'http://localhost:3000/api';

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // --- AUTHENTICATION ---

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      
      // Save token securely
      await _storage.write(key: 'jwt_token', value: response.data['token']);
      
      return response.data['user'];
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Connection failed');
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      await _dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'role': 'user', // Default role for new sign-ups
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Registration failed');
    }
  }

  // --- DATA FETCHING ---

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await _dio.get('/dashboard');
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to load dashboard');
    }
  }

  // --- WATER TRACKER ---
  
  Future<void> updateWater(int amountMl) async {
    try {
      await _dio.post('/water', data: {'water_consumed_ml': amountMl});
    } on DioException catch (e) {
      throw Exception(e.response?.data['error'] ?? 'Failed to update water');
    }
  }
} 