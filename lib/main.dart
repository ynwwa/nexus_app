import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://95e8221b00c5419fad0d892c4411978c@app.glitchtip.com/30409';
      options.tracesSampleRate = 1.0;
    },
    appRunner: () => runApp(const NexusApp()),
  );
}

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YNWWA Nexus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF8B5CF6),
        scaffoldBackgroundColor: const Color(0xFF090B12),
      ),
      home: const NexusDashboard(),
    );
  }
}

enum TaskPriority { high, medium, low }

class NexusTask {
  final String id;
  final String title;
  final String tag;
  final TaskPriority priority;
  bool done;

  NexusTask({
    required this.id,
    required this.title,
    required this.tag,
    required this.priority,
    this.done = false,
  });
}

class NexusDashboard extends StatefulWidget {
  const NexusDashboard({super.key});

  @override
  State<NexusDashboard> createState() => _NexusDashboardState();
}

class _NexusDashboardState extends State<NexusDashboard> {
  String _filter = 'Все';
  String _searchQuery = '';

  final List<NexusTask> _tasks = [
    NexusTask(
      id: '1',
      title: 'Деплой YNWWA // NEXUS на GitHub Pages',
      tag: 'Web & Canvas',
      priority: TaskPriority.high,
      done: true,
    ),
    NexusTask(
      id: '2',
      title: 'Настройка OAuth входа через Google и GitHub',
      tag: 'Firebase Auth',
      priority: TaskPriority.high,
      done: true,
    ),
    NexusTask(
      id: '3',
      title: 'Перехват тестового исключения в GlitchTip',
      tag: 'Sentry SDK',
      priority: TaskPriority.medium,
      done: false,
    ),
    NexusTask(
      id: '4',
      title: 'Сборка релизного APK и публикация в RuStore',
      tag: 'CI/CD',
      priority: TaskPriority.low,
      done: false,
    ),
  ];

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return const Color(0xFFF43F5E);
      case TaskPriority.medium:
        return const Color(0xFFF59E0B);
      case TaskPriority.low:
        return const Color(0xFF06B6D4);
    }
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 'Высокий';
      case TaskPriority.medium:
        return 'Средний';
      case TaskPriority.low:
        return 'Низкий';
    }
  }

  Future<void> _sendGlitchTipTest() async {
    try {
      throw Exception('Тестовая ошибка YNWWA Nexus (Журнал №5) для GlitchTip');
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF1E1B4B),
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF34D399)),
              SizedBox(width: 10),
              Expanded(child: Text('Исключение успешно отправлено в GlitchTip')),
            ],
          ),
        ),
      );
    }
  }

  void _openCreateSheet() {
    final titleCtrl = TextEditingController();
    final tagCtrl = TextEditingController(text: 'Разработка');
    TaskPriority selectedPriority = TaskPriority.medium;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121624),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Новая задача в Nexus',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Название задачи',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tagCtrl,
                    decoration: InputDecoration(
                      labelText: 'Модуль / тег',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Приоритет:', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 8),
                  Row(
                    children: TaskPriority.values.map((p) {
                      final active = selectedPriority == p;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_priorityLabel(p)),
                          selected: active,
                          selectedColor: _priorityColor(p).withOpacity(0.3),
                          onSelected: (_) => setModalState(() => selectedPriority = p),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: () {
                        final text = titleCtrl.text.trim();
                        if (text.isEmpty) return;
                        setState(() {
                          _tasks.insert(
                            0,
                            NexusTask(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              title: text,
                              tag: tagCtrl.text.trim().isEmpty ? 'Общее' : tagCtrl.text.trim(),
                              priority: selectedPriority,
                            ),
                          );
                        });
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.bolt),
                      label: const Text('Создать задачу'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _tasks.where((t) => t.done).length;
    final progress = _tasks.isEmpty ? 0.0 : doneCount / _tasks.length;

    final filtered = _tasks.where((t) {
      final matchesFilter = _filter == 'Все' ||
          (_filter == 'Активные' && !t.done) ||
          (_filter == 'Готово' && t.done);
      final matchesQuery = t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.tag.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Row(
          children: [
            Icon(Icons.hub, color: Color(0xFF06B6D4)),
            SizedBox(width: 10),
            Text('YNWWA // NEXUS', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Тест ошибки GlitchTip',
            icon: const Icon(Icons.bug_report, color: Color(0xFFF43F5E)),
            onPressed: _sendGlitchTipTest,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateSheet,
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF4C1D95), Color(0xFF0E7490)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Прогресс спринта · Журнал № 5',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.black26,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF34D399)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Завершено $doneCount из ${_tasks.length} модулей',
                    style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Поиск по задачам и тегам...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF131726),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: ['Все', 'Активные', 'Готово'].map((tab) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(tab),
                    selected: _filter == tab,
                    onSelected: (_) => setState(() => _filter = tab),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 84),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final pColor = _priorityColor(item.priority);
                  return Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF43F5E).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete_sweep, color: Color(0xFFF43F5E)),
                    ),
                    onDismissed: (_) => setState(() => _tasks.remove(item)),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131726),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: item.done,
                          activeColor: const Color(0xFF10B981),
                          onChanged: (v) => setState(() => item.done = v ?? false),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: item.done ? TextDecoration.lineThrough : null,
                            color: item.done ? Colors.white54 : Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: pColor.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _priorityLabel(item.priority),
                                  style: TextStyle(fontSize: 11, color: pColor, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(item.tag, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                            ],
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18, color: Colors.white38),
                          onPressed: () => setState(() => _tasks.remove(item)),
                        ),
                      ),
                    ),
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
