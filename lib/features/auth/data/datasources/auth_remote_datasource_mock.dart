import 'package:sysworks_talleres/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sysworks_talleres/features/auth/data/models/user_model.dart';

/// Mock de AuthRemoteDataSource para desarrollo sin backend.
/// Permite probar la UI sin conexión a servidor real.
final class AuthRemoteDataSourceMock implements AuthRemoteDataSource {
  static const _mockAccessToken = 'mock_access_token_12345';
  static const _mockRefreshToken = 'mock_refresh_token_67890';

  // Usuarios de prueba disponibles:
  // Email: admin@sysworks.com   | Password: admin123
  // Email: operario@sysworks.com | Password: operario123
  // Email: supervisor@sysworks.com | Password: supervisor123

  static final _users = {
    'admin@sysworks.com': UserModel(
      id: 1,
      name: 'Admin Usuario',
      email: 'admin@sysworks.com',
      role: 'admin',
      permissions: [
        'workshops.view',
        'workshops.create',
        'orders.view',
        'operations.view',
        'operations.create',
        'reports.view',
        'users.manage',
      ],
      workshopIds: [1, 2, 3], // Acceso a todos los talleres
    ),
    'operario@sysworks.com': UserModel(
      id: 2,
      name: 'Juan Operario',
      email: 'operario@sysworks.com',
      role: 'operator',
      permissions: [
        'workshops.view',
        'orders.view',
        'operations.view',
        'operations.create',
      ],
      workshopIds: [1], // Solo taller 1
    ),
    'supervisor@sysworks.com': UserModel(
      id: 3,
      name: 'María Supervisor',
      email: 'supervisor@sysworks.com',
      role: 'supervisor',
      permissions: [
        'workshops.view',
        'orders.view',
        'operations.view',
        'operations.create',
        'reports.view',
      ],
      workshopIds: [1, 2], // Talleres 1 y 2
    ),
  };

  @override
  Future<({UserModel user, String accessToken, String refreshToken})> login({
    required String email,
    required String password,
  }) async {
    // Simular latencia de red
    await Future.delayed(const Duration(milliseconds: 800));

    final user = _users[email.toLowerCase()];

    if (user == null) {
      throw Exception('Usuario no encontrado');
    }

    // En mock aceptamos: admin123, operario123, supervisor123
    final expectedPassword = user.role == 'admin'
        ? 'admin123'
        : user.role == 'operator'
            ? 'operario123'
            : 'supervisor123';

    if (password != expectedPassword) {
      throw Exception('Credenciales inválidas');
    }

    return (
      user: user,
      accessToken: _mockAccessToken,
      refreshToken: _mockRefreshToken,
    );
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // No hace nada en mock
  }

  @override
  Future<String> refreshToken(String currentRefreshToken) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockAccessToken; // Devuelve el mismo token
  }

  @override
  Future<UserModel> getMe() async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Devuelve el usuario admin por defecto
    return _users['admin@sysworks.com']!;
  }
}
