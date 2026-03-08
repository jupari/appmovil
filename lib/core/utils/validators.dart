/// Utilidad para validación de campos de formulario.
/// Todos los validadores retornan null si es válido, o un mensaje de error.
abstract final class AppValidators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'El correo es requerido.';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) return 'Correo electrónico no válido.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'La contraseña es requerida.';
    if (value.length < 6) return 'Mínimo 6 caracteres.';
    return null;
  }

  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'Este campo'} es requerido.';
    }
    return null;
  }

  static String? positiveInt(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa una cantidad.';
    final parsed = int.tryParse(value);
    if (parsed == null) return 'Debe ser un número entero.';
    if (parsed <= 0) return 'Debe ser mayor que cero.';
    return null;
  }

  static String? operationQuantity(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa la cantidad.';
    final parsed = int.tryParse(value);
    if (parsed == null) return 'Solo números enteros.';
    if (parsed <= 0) return 'La cantidad debe ser mayor que cero.';
    if (parsed > 9999) return 'Cantidad demasiado alta. Verifica.';
    return null;
  }
}
