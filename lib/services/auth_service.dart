import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  AuthService({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<User> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _apiService.post('/api/auth/register', {
      'email': email,
      'password': password,
      'confirm_password': confirmPassword,
    });

    return _userFromResponse(response);
  }

  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post('/api/auth/login', {
      'email': email,
      'password': password,
    });

    return _userFromResponse(response);
  }

  Future<User> currentUser() async {
    final response = await _apiService.get('/api/auth/me');

    return _userFromResponse(response);
  }

  Future<void> logout() async {
    try {
      await _apiService.post('/api/auth/logout', {});
    } finally {
      await _apiService.clearSession();
    }
  }

  User _userFromResponse(dynamic response) {
    final data = response as Map<String, dynamic>;
    final userJson = data['user'] as Map<String, dynamic>;

    return User.fromJson(userJson);
  }
}