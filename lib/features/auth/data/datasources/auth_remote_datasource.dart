import 'package:sysworks_talleres/core/constants/api_endpoints.dart';
import 'package:sysworks_talleres/core/error/exceptions.dart';
import 'package:sysworks_talleres/core/network/api_client.dart';
import 'package:sysworks_talleres/features/auth/data/models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<({UserModel user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  });

  Future<void> logout();
  Future<String> refreshToken(String currentRefreshToken);
  Future<UserModel> getMe();
}

final class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  const AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<({UserModel user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = response.data!;
    return (
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
    );
  }

  @override
  Future<void> logout() async {
    await _apiClient.post<void>(ApiEndpoints.logout);
  }

  @override
  Future<String> refreshToken(String currentRefreshToken) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {'refresh_token': currentRefreshToken},
    );
    final newToken = response.data?['access_token'] as String?;
    if (newToken == null) throw const SessionExpiredException();
    return newToken;
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _apiClient.get<Map<String, dynamic>>(ApiEndpoints.me);
    return UserModel.fromJson(response.data!);
  }
}
