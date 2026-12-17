import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

const FirebaseOptions _firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyB_Wk0xcyomCAk3pUtTWmtwCgDLXtI7Tis',
  authDomain: 'ynwwa-nexus.firebaseapp.com',
  projectId: 'ynwwa-nexus',
  storageBucket: 'ynwwa-nexus.firebasestorage.app',
  messagingSenderId: '93428539723',
  appId: '1:93428539723:web:8e104c1f0a934a777b88ce',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: _firebaseOptions);
  } catch (_) {}
  runApp(const NexusApp());
}

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'YNWWA // NEXUS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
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
          return TasksScreen(user: snapshot.data!);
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

  Future<void> _signIn(AuthProvider provider) async {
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
      setState(() => _error = '${e.code}: ${e.message ?? ""}');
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
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.flutter_dash,
                        size: 56, color: Colors.indigoAccent),
                    const SizedBox(height: 14),
                    const Text(
                      'YNWWA // NEXUS',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Вход через Google или GitHub (Firebase Auth)',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _signIn(GoogleAuthProvider()),
                        icon: const Icon(Icons.g_mobiledata, size: 28),
                        label: const Text('Войти через Google'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _signIn(GithubAuthProvider()),
                        icon: const Icon(Icons.code),
                        label: const Text('Войти через GitHub'),
                      ),
                    ),
                    if (_loading) ...[
                      const SizedBox(height: 16),
                      const CircularProgressIndicator(),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.redAccent, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TasksScreen extends StatefulWidget {
  final User user;
  const TasksScreen({super.key, required this.user});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _controller = TextEditingController();
  late Future<QuerySnapshot> _tasksFuture;

  CollectionReference get _tasksRef =>
      FirebaseFirestore.instance.collection('tasks');

  @override
  void initState() {
    super.initState();
    _tasksFuture = _readTasksFromDb();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Чтение из БД (Cloud Firestore)
  Future<QuerySnapshot> _readTasksFromDb() {
    return _tasksRef.get();
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = _readTasksFromDb();
    });
  }

  // Запись в БД (Cloud Firestore)
  Future<void> _writeTaskToDb() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    try {
      await _tasksRef.add({
        'title': text,
        'author': widget.user.email ?? 'ynwwa',
        'createdAt': FieldValue.serverTimestamp(),
      });
      _refreshTasks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка записи в БД: $e')),
        );
      }
    }
  }

  Future<void> _deleteTaskFromDb(String docId) async {
    try {
      await _tasksRef.doc(docId).delete();
      _refreshTasks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.user.displayName ?? widget.user.email ?? 'ynwwa';

    return Scaffold(
      appBar: AppBar(
        title: const Text('YNWWA // NEXUS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Обновить из БД',
            onPressed: _refreshTasks,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(userName),
                subtitle: Text(widget.user.email ?? widget.user.uid),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.hourglass_bottom),
                    label: const Text('FutureBuilder'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FutureBuilderScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.cloud_download),
                    label: const Text('GetX + HTTP'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GetXHttpScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Новая задача в БД...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _writeTaskToDb(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _writeTaskToDb,
                  child: const Text('Записать'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: FutureBuilder<QuerySnapshot>(
                future: _tasksFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ошибка чтения БД: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: _refreshTasks,
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('В БД пока нет записей — добавь первую выше'),
                    );
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map?;
                      final title = '${data?['title'] ?? 'Без названия'}';
                      final author = '${data?['author'] ?? 'ynwwa'}';

                      return Card(
                        child: ListTile(
                          title: Text(title),
                          subtitle: Text('Автор: $author'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskDetailScreen(
                                  docId: doc.id,
                                  title: title,
                                  author: author,
                                ),
                              ),
                            );
                          },
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteTaskFromDb(doc.id),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskDetailScreen extends StatelessWidget {
  final String docId;
  final String title;
  final String author;

  const TaskDetailScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Детали задачи')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text('ID в БД: $docId'),
                const SizedBox(height: 6),
                Text('Автор: $author'),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Назад (Navigator.pop)'),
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

class FutureBuilderScreen extends StatefulWidget {
  const FutureBuilderScreen({super.key});

  @override
  State<FutureBuilderScreen> createState() => _FutureBuilderScreenState();
}

class _FutureBuilderScreenState extends State<FutureBuilderScreen> {
  Future<dynamic>? _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _fetchUsers();
  }

  Future<dynamic> _fetchUsers() async {
    final response = await http
        .get(Uri.parse('https://jsonplaceholder.typicode.com/users'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Ошибка: ${response.statusCode}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FutureBuilder + Navigator')),
      body: FutureBuilder<dynamic>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }
          final users = (snapshot.data as List?) ?? [];
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index] as Map;
              return Card(
                child: ListTile(
                  title: Text('${user['name'] ?? ''}'),
                  subtitle: Text('${user['email'] ?? ''}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserDetailScreen(userData: user),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class UserDetailScreen extends StatelessWidget {
  final Map userData;
  const UserDetailScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${userData['name'] ?? 'Детали'}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: ${userData['email'] ?? ''}'),
                const SizedBox(height: 6),
                Text('Телефон: ${userData['phone'] ?? ''}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Назад'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PostsController extends GetxController {
  final posts = [].obs;
  final isLoading = false.obs;
  final requestCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

  Future<void> fetchPosts() async {
    isLoading.value = true;
    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=10'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        posts.assignAll(jsonDecode(response.body) as List);
        requestCount.value++;
      }
    } finally {
      isLoading.value = false;
    }
  }
}

class GetXHttpScreen extends StatelessWidget {
  const GetXHttpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(PostsController());
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX + Obs + HTTP'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: c.fetchPosts),
        ],
      ),
      body: Obx(() {
        if (c.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Постов: ${c.posts.length} | Запросов: ${c.requestCount.value}',
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: c.posts.length,
                itemBuilder: (context, i) {
                  final p = c.posts[i] as Map;
                  return Card(
                    child: ListTile(
                      title: Text('${p['title'] ?? ''}'),
                      subtitle: Text('${p['body'] ?? ''}'),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
