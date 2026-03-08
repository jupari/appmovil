import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sysworks_talleres/app/theme/app_colors.dart';
import 'package:sysworks_talleres/app/theme/app_typography.dart';
import 'package:sysworks_talleres/core/auth/biometric_service.dart';
import 'package:sysworks_talleres/core/di/injection_container.dart';
import 'package:sysworks_talleres/core/utils/validators.dart';
import 'package:sysworks_talleres/shared/widgets/app_button.dart';
import 'package:sysworks_talleres/shared/widgets/app_text_field.dart';
import 'package:sysworks_talleres/shared/widgets/loading_overlay.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_event.dart';
import 'package:sysworks_talleres/features/auth/presentation/bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Estado de biometría
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  String _biometricLabel = 'Biometría';

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    final service = sl<BiometricService>();
    final available = await service.isAvailable();
    final enabled = await service.isEnabled();
    final label = await service.getBiometricLabel();

    if (mounted) {
      setState(() {
        _biometricAvailable = available;
        _biometricEnabled = enabled;
        _biometricLabel = label;
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;
    context.read<AuthBloc>().add(
          AuthLoginEvent(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _biometricLogin() {
    context.read<AuthBloc>().add(const AuthBiometricLoginEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          _showErrorSnack(context, state.message);
        }
      },
      builder: (context, state) {
        return LoadingOverlay(
          isLoading: state is AuthLoading,
          message: state is AuthLoading ? 'Iniciando sesión...' : null,
          child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 40),
                        _Header(),
                        const SizedBox(height: 44),
                        _LoginForm(
                          formKey: _formKey,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          onSubmit: _submit,
                          isLoading: state is AuthLoading,
                        ),
                        if (_biometricAvailable && _biometricEnabled) ...[
                          const SizedBox(height: 24),
                          _BiometricButton(
                            label: _biometricLabel,
                            onTap: state is AuthLoading ? null : _biometricLogin,
                          ),
                        ],
                        const SizedBox(height: 40),
                        _AppVersion(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showErrorSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 4),
        ),
      );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.factory_rounded,
            color: Colors.white,
            size: 48,
          ),
        ),
        const SizedBox(height: 20),
        const Text('SysWorks', style: AppTypography.headlineLarge),
        const SizedBox(height: 6),
        Text(
          'Talleres de Producción',
          style: AppTypography.bodyLarge.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
          ),
        ),
      ],
    );
  }
}

// ─── Formulario ───────────────────────────────────────────────────────────────

class _LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onSubmit;
  final bool isLoading;

  const _LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.onSubmit,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Correo electrónico',
            hint: 'coordinador@empresa.com',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            validator: AppValidators.email,
            prefixIcon: const Icon(Icons.email_outlined),
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Contraseña',
            controller: passwordController,
            obscureText: true,
            validator: AppValidators.password,
            prefixIcon: const Icon(Icons.lock_outline),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmit(),
          ),
          const SizedBox(height: 28),
          AppButton(
            label: 'Iniciar sesión',
            onPressed: isLoading ? null : onSubmit,
            isLoading: isLoading,
            icon: Icons.login,
          ),
        ],
      ),
    );
  }
}

// ─── Botón biométrico ─────────────────────────────────────────────────────────

class _BiometricButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _BiometricButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'o',
                style: AppTypography.bodySmall.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.4),
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.fingerprint, size: 26),
          label: Text('Entrar con $label'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Versión de la app ────────────────────────────────────────────────────────

class _AppVersion extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      'v1.0.0',
      style: AppTypography.labelSmall.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
      ),
      textAlign: TextAlign.center,
    );
  }
}
