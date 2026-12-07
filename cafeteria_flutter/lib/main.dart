import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'common.dart';
import 'client.dart';
import 'staff.dart';
import 'employee.dart';
import 'onboarding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  runApp(CafeteriaApp(seenOnboarding: seenOnboarding));
}

class CafeteriaApp extends StatefulWidget {
  final bool seenOnboarding;
  const CafeteriaApp({super.key, required this.seenOnboarding});

  @override
  State<CafeteriaApp> createState() => _CafeteriaAppState();
}

class _CafeteriaAppState extends State<CafeteriaApp> {
  late bool _seenOnboarding = widget.seenOnboarding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cafetería',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
        useMaterial3: true,
      ),
      home: _seenOnboarding
          ? const AuthGate()
          : OnboardingScreen(
              onFinish: () => setState(() => _seenOnboarding = true),
            ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = authSnap.data;
        if (user == null) {
          return const LoginScreen();
        }
        return StreamBuilder<DocumentSnapshot>(
          stream: db.collection('users').doc(user.uid).snapshots(),
          builder: (context, roleSnap) {
            if (!roleSnap.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final data = roleSnap.data!.data() as Map<String, dynamic>? ?? {};
            final role = (data['role'] ?? 'cliente').toString().toLowerCase();

            if (role == 'staff' || role == 'admin') {
              return const StaffHome();
            }
            if (role == 'empleado' || role == 'employee') {
              return const EmployeeHome();
            }
            return const ClientHome();
          },
        );
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final codeCtrl = TextEditingController();

  bool esRegistro = false;
  bool cargando = false;
  String rolSeleccionado = 'cliente'; // 'cliente', 'empleado' o 'staff'

  Future<void> _submit() async {
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final codigoIngresado = codeCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      return snack(context, 'Completa correo y contraseña.');
    }

    if (esRegistro && rolSeleccionado != 'cliente' && codigoIngresado.isEmpty) {
      return snack(
        context,
        rolSeleccionado == 'staff'
            ? 'Ingresa el código especial de Administrador.'
            : 'Ingresa el código especial de Empleado.',
      );
    }

    setState(() => cargando = true);
    UserCredential? cred;

    try {
      if (esRegistro) {
        cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: pass,
        );

        await db.collection('users').doc(cred.user!.uid).set({
          'name': nameCtrl.text.trim().isEmpty
              ? email.split('@').first
              : nameCtrl.text.trim(),
          'email': email,
          'role': rolSeleccionado,
          if (rolSeleccionado != 'cliente') 'codigoUsado': codigoIngresado,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: pass,
        );
      }
    } on FirebaseException catch (e) {
      if (cred != null && cred.user != null) {
        try {
          await cred.user!.delete();
        } catch (_) {}
      }
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        final msg = e.code == 'permission-denied'
            ? 'Código incorrecto o permiso denegado (${e.code}).'
            : '${e.code}: ${e.message}';
        snack(context, msg);
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_cafe, size: 64, color: Colors.brown),
                const SizedBox(height: 12),
                Text(
                  esRegistro ? 'Crear cuenta' : 'Iniciar sesión',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                if (esRegistro) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tipo de cuenta:',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'cliente',
                        label: Text('Cliente'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: 'empleado',
                        label: Text('Empleado'),
                        icon: Icon(Icons.badge),
                      ),
                      ButtonSegment(
                        value: 'staff',
                        label: Text('Admin'),
                        icon: Icon(Icons.admin_panel_settings),
                      ),
                    ],
                    selected: {rolSeleccionado},
                    onSelectionChanged: (set) {
                      setState(() {
                        rolSeleccionado = set.first;
                        codeCtrl.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                if (esRegistro && rolSeleccionado != 'cliente') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: codeCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: rolSeleccionado == 'staff'
                          ? 'Código secreto de Administrador'
                          : 'Código secreto de Empleado',
                      helperText: 'Solicita esta clave al encargado de la cafetería',
                      prefixIcon: const Icon(Icons.vpn_key),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: cargando ? null : _submit,
                    child: Text(
                      cargando
                          ? 'Procesando…'
                          : (esRegistro ? 'Registrarme' : 'Entrar'),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    esRegistro = !esRegistro;
                    rolSeleccionado = 'cliente';
                    codeCtrl.clear();
                  }),
                  child: Text(
                    esRegistro
                        ? '¿Ya tienes cuenta? Inicia sesión'
                        : '¿No tienes cuenta? Regístrate',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}