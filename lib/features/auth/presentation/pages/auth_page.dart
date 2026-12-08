import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/auth_notifier.dart';

/// Pantalla de Autenticación de Ana App
/// Diseñada con tolerancia a fallos, soporte para modo Demo/Invitado inmediato
/// y UX móvil optimizada (teclado, alternar contraseña y acciones sugeridas).
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool _obscurePassword = true;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = 'demo@ana.app';
      _passwordController.text = 'password123';
      if (!isLogin) {
        _nameController.text = 'Usuario Demo';
      }
    });
    context.read<AuthNotifier>().clearError();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final authNotifier = context.read<AuthNotifier>();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (isLogin) {
      await authNotifier.signInWithEmail(
        email: email,
        password: password,
      );
    } else {
      await authNotifier.registerWithEmail(
        email: email,
        password: password,
        name: _nameController.text.trim(),
      );
    }
  }

  Future<void> _enterAsGuest() async {
    final authNotifier = context.read<AuthNotifier>();
    await authNotifier.enterGuestMode();
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = context.watch<AuthNotifier>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isLogin ? 'Iniciar sesión' : 'Crear cuenta'),
        centerTitle: true,
        actions: [
          // Acceso directo a modo demo desde el AppBar
          TextButton.icon(
            onPressed: authNotifier.isLoading ? null : _enterAsGuest,
            icon: const Icon(Icons.bolt, color: Colors.amber, size: 20),
            label: const Text(
              'Modo Demo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo / Icono
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_person_rounded,
                        size: 44,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Titular
                  Text(
                    'Bienvenido a Ana',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tu asistente personal y organizador contextual',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Campo Nombre (solo en registro)
                  if (!isLogin) ...[
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Tu nombre',
                        prefixIcon: Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (!isLogin && (value == null || value.trim().isEmpty)) {
                          return 'Introduce tu nombre';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Campo Email
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    validator: (value) {
                      if (value == null || !value.contains('@') || !value.contains('.')) {
                        return 'Introduce un correo válido (ej: tu@correo.com)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Campo Contraseña con ojo para mostrar/ocultar
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Mínimo 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Botón principal (Iniciar sesión o Registrarse)
                  ElevatedButton(
                    onPressed: authNotifier.isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: authNotifier.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            isLogin ? 'Iniciar sesión' : 'Crear cuenta y entrar',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),

                  // Cambio entre Login y Registro
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isLogin = !isLogin;
                      });
                      authNotifier.clearError();
                    },
                    child: Text(
                      isLogin
                          ? '¿No tienes cuenta? Regístrate gratis'
                          : '¿Ya tienes cuenta? Inicia sesión aquí',
                    ),
                  ),

                  // Banner de Error inteligente con acción asistida
                  if (authNotifier.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(25),
                        border: Border.all(color: Colors.red.withAlpha(80)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  authNotifier.errorMessage!,
                                  style: const TextStyle(color: Colors.red, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                          // Acción sugerida cuando no existe la cuenta
                          if (authNotifier.suggestedAction == 'register' && isLogin) ...[
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  isLogin = false;
                                });
                                authNotifier.clearError();
                              },
                              icon: const Icon(Icons.person_add_alt_1, size: 16),
                              label: const Text('Registrar cuenta con estos datos'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red[800],
                                side: BorderSide(color: Colors.red.withAlpha(120)),
                              ),
                            ),
                          ],
                          // Acción sugerida cuando hay problema de red
                          if (authNotifier.suggestedAction == 'offline') ...[
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: _enterAsGuest,
                              icon: const Icon(Icons.offline_bolt, size: 16),
                              label: const Text('Entrar en Modo Sin Conexión / Demo'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber[800],
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const Divider(height: 32),

                  // Botón grande destacado: Modo Demo / Invitado
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: theme.colorScheme.primary.withAlpha(60)),
                    ),
                    color: theme.colorScheme.primary.withAlpha(12),
                    child: InkWell(
                      onTap: authNotifier.isLoading ? null : _enterAsGuest,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: theme.colorScheme.primary,
                              child: const Icon(Icons.person_outline_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Entrar como Invitado (Modo Demo)',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  Text(
                                    'Acceso inmediato garantizado sin registro previo',
                                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _fillDemoCredentials,
                    icon: const Icon(Icons.auto_fix_high, size: 18),
                    label: const Text('Rellenar credenciales de prueba'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
