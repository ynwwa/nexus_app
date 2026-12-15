import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

const FirebaseOptions _firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyB_Wk0xcyomCAk3pUtTWmtwCgDLXtI7Tis',
  authDomain: 'ynwwa-nexus.firebaseapp.com',
  projectId: 'ynwwa-nexus',
  storageBucket: 'ynwwa-nexus.firebasestorage.app',
  messagingSenderId: '93428539723',
  appId: '1:93428539723:web:8e104c1f0a934a777b88ce',
  measurementId: 'G-P6DBG25XEG',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: _firebaseOptions);
  } catch (_) {}

  try {
    await SentryFlutter.init(
      (options) {
        options.dsn = 'ВСТАВЬ_СВОЙ_ПОЛНЫЙ_GLITCHTIP_DSN';
        options.tracesSampleRate = 1.0;
        options.enableAutoSessionTracking = false;
      },
      appRunner: () => runApp(const NexusApp()),
    );
  } catch (_) {
    runApp(const NexusApp());
  }
}

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YNWWA // NEXUS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF090B12),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          secondary: Color(0xFF06B6D4),
          surface: Color(0xFF131726),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return NexusHomeScreen(user: snapshot.data!);
        }
        return const LoginScreen();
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
  bool _loading = false;
  String? _error;

  Future<void> _signInWithProvider(AuthProvider provider) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF131726),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.hub, size: 52, color: Color(0xFF06B6D4)),
                  const SizedBox(height: 16),
                  const Text(
                    'YNWWA // NEXUS',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Войдите через Google или GitHub',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _signInWithProvider(GoogleAuthProvider()),
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text('Войти через Google'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _signInWithProvider(GithubAuthProvider()),
                      icon: const Icon(Icons.code),
                      label: const Text('Войти через GitHub'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                      ),
                    ),
                  ),
                  if (_loading) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NexusHomeScreen extends StatefulWidget {
  final User user;
  const NexusHomeScreen({super.key, required this.user});

  @override
  State<NexusHomeScreen> createState() => _NexusHomeScreenState();
}

class _NexusHomeScreenState extends State<NexusHomeScreen> {
  final List> _tasks = [
    {'title': 'Деплой YNWWA // NEXUS на GitHub Pages', 'done': true},
    {'title': 'Вход через Google и GitHub во Flutter', 'done': true},
    {'title': 'Перехват тестового исключения в GlitchTip', 'done': false},
    {'title': 'Сборка APK и публикация в RuStore', 'done': false},
  ];

  Future<void> _sendGlitchTipTest() async {
    try {
      throw Exception('Тестовая ошибка YNWWA Nexus (Журнал №5) для GlitchTip');
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Исключение отправлено в GlitchTip')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _tasks.where((t) => t['done'] == true).length;
    final progress = _tasks.isEmpty ? 0.0 : doneCount / _tasks.length;
    final displayName =
        widget.user.displayName ?? widget.user.email ?? 'Пользователь';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090B12),
        title: const Text(
          'YNWWA // NEXUS',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Отправить тестовую ошибку в GlitchTip',
            icon: const Icon(Icons.bug_report, color: Color(0xFFF43F5E)),
            onPressed: _sendGlitchTipTest,
          ),
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4C1D95), Color(0xFF0E7490)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Привет, $displayName',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.user.email != null)
                  Text(
                    widget.user.email!,
                    style: const TextStyle(color: Colors.white70),
                  ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.black26,
                  color: const Color(0xFF34D399),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 8),
                Text('Выполнено: $doneCount из ${_tasks.length}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._tasks.map(
            (task) => Card(
              color: const Color(0xFF131726),
              child: CheckboxListTile(
                value: task['done'] as bool,
                title: Text(task['title'] as String),
                onChanged: (val) =>
                    setState(() => task['done'] = val ?? false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
