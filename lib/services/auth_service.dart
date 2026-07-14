import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';
import 'token_storage.dart';

class AuthService {
  static Future<AppUser> login(String username, String password) async {
    final data = await ApiService.post(ApiConfig.login, body: {
      'username': username,
      'password': password,
    });
    await TokenStorage.saveTokens(access: data['access'], refresh: data['refresh']);
    return AppUser.fromJson(data['user']);
  }

  static Future<void> register({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String password2,
  }) async {
    await ApiService.post(ApiConfig.register, body: {
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'password': password,
      'password2': password2,
    });
  }

  static Future<void> logout() async {
    await TokenStorage.clear();
  }

  static Future<bool> isLoggedIn() async {
    return TokenStorage.hasTokens();
  }

  static Future<UserProfile> getProfile() async {
    final data = await ApiService.get(ApiConfig.profile, auth: true);
    return UserProfile.fromJson(data);
  }

  static Future<UserProfile> updateProfile(UserProfile profile) async {
    final data = await ApiService.patch(ApiConfig.profile, body: profile.toJson(), auth: true);
    return UserProfile.fromJson(data);
  }

  static Future<void> changePassword(String oldPassword, String newPassword) async {
    await ApiService.post(ApiConfig.changePassword, body: {
      'old_password': oldPassword,
      'new_password': newPassword,
    }, auth: true);
  }

  static Future<void> forgotPassword(String email) async {
    await ApiService.post(ApiConfig.forgotPassword, body: {'email': email});
  }
}
