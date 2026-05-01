import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../shared/models/auth_user.dart';

class AuthRepository {
  final Dio dio;
  final SecureStorageService storage;

  AuthRepository({
    required this.dio,
    required this.storage,
  });

  Future<(String, AuthUser)> login({
    required String email,
    required String password,
    String deviceName = 'mobile-app',
  }) async {
    final response = await dio.post(
      '/login',
      data: {
        'email': email,
        'password': password,
        'device_name': deviceName,
      },
    );

    final token = response.data['token'] as String;
    final user = AuthUser.fromJson(response.data['user'] as Map<String, dynamic>);

    await storage.write(AppConstants.tokenKey, token);
    await storage.write(AppConstants.userRoleKey, user.role);

    return (token, user);
  }

  Future<AuthUser> me() async {
    final response = await dio.get('/me');
    return AuthUser.fromJson(response.data['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String password,
    required String passwordConfirmation,
  }) async {
    await dio.post(
      '/change-password',
      data: {
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> logout() async {
    try {
      await dio.post('/logout');
    } catch (_) {
      // Ignore API failure, still clear local token
    }

    await storage.deleteAll();
  }

  Future<String?> getStoredToken() async {
    return storage.read(AppConstants.tokenKey);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.read(dioProvider),
    storage: ref.read(secureStorageProvider),
  );
});