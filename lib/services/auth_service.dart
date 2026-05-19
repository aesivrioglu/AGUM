import 'api_client.dart';

class AuthService {
  final ApiClient _client;

  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  Future<bool> login(String email, String password) async {
    final data = await _client.post('/login.php', body: {
      'email': email,
      'password': password,
    });
    return data == true;
  }

  Future<void> register(
      String username, String email, String password) async {
    // Throws ApiException on failure (duplicate email, validation etc.)
    await _client.post('/register.php', body: {
      'username': username,
      'email': email,
      'password': password,
    });
  }
}
