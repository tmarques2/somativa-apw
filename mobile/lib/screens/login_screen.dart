import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../services/session_storage.dart';
import 'registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.onAuthenticated, super.key});

  final ValueChanged<String> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _accentRed = Color(0xFFE50914);

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _sessionStorage = SessionStorage();

  bool _isSubmitting = false;
  bool _isPasswordVisible = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _authService.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final accessToken = await _authService.login(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      );
      await _sessionStorage.saveAccessToken(accessToken);

      if (!mounted) {
        return;
      }

      widget.onAuthenticated(accessToken);
    } on AuthException catch (exception) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = switch (exception.failure) {
          AuthFailure.invalidCredentials => 'Usuário ou senha incorretos.',
          AuthFailure.registrationRejected =>
            'Não foi possível fazer login. Confira seus dados.',
          AuthFailure.connection => 'Não foi possível conectar à API. Confira o servidor e o endereço configurado.',
          AuthFailure.invalidResponse =>
            'A API retornou uma resposta de login inválida.',
        };
      });
    } on PlatformException {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'Não foi possível salvar sua sessão com segurança. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/fundo-login.png', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xF208080B),
                  Color(0xD908080B),
                  Color(0x9908080B),
                ],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 28,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 430),
                          child: _buildLoginCard(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xE6111115),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Image.asset(
                'assets/images/logo.png',
                width: 220,
                height: 54,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'A SUA SESSÃO COMEÇA AGORA',
              style: TextStyle(
                color: Color(0xFFFF555D),
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bem-vindo de volta',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Entre para descobrir o que assistir hoje.',
              style: TextStyle(color: Color(0xFFAAAAAF), fontSize: 14),
            ),
            const SizedBox(height: 26),
            _buildUsernameField(),
            const SizedBox(height: 18),
            _buildPasswordField(),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                key: const Key('login-error'),
                style: const TextStyle(color: Color(0xFFFF9B78), fontSize: 13),
              ),
            ],
            const SizedBox(height: 24),
            _buildSubmitButton(),
            const SizedBox(height: 22),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RegistrationScreen(),
                  ),
                );
              },
              child: const Text('Ainda não tem uma conta? Cadastre-se'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsernameField() {
    return TextFormField(
      key: const Key('username-field'),
      controller: _usernameController,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      enableSuggestions: false,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(
        label: 'Usuário',
        hint: 'Digite seu usuário',
        icon: Icons.person_outline,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Informe seu usuário.';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      key: const Key('password-field'),
      controller: _passwordController,
      obscureText: !_isPasswordVisible,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      style: const TextStyle(color: Colors.white),
      decoration:
          _inputDecoration(
            label: 'Senha',
            hint: 'Digite sua senha',
            icon: Icons.lock_outline,
          ).copyWith(
            suffixIcon: IconButton(
              tooltip: _isPasswordVisible ? 'Ocultar senha' : 'Mostrar senha',
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              icon: Icon(
                _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFFAAAAAF),
              ),
            ),
          ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Informe sua senha.';
        }
        return null;
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    const idleBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(color: Color(0x1AFFFFFF)),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFFAAAAAF)),
      labelStyle: const TextStyle(color: Color(0xFFD0D0D3)),
      hintStyle: const TextStyle(color: Color(0xFF77777D)),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      border: idleBorder,
      enabledBorder: idleBorder,
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: _accentRed, width: 1.4),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFFF9B78)),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFFF9B78), width: 1.4),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_accentRed, Color(0xFFB20710)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66700000),
              blurRadius: 16,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('login-button'),
            onTap: _isSubmitting ? null : _submit,
            borderRadius: BorderRadius.circular(14),
            child: Center(
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Entrar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
