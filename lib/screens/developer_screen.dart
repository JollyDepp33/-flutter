import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeveloperScreen extends StatefulWidget {
  const DeveloperScreen({super.key});

  @override
  State<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends State<DeveloperScreen> {
  static const _groupKey = 'developer_group';
  static const _contactKey = 'developer_contact';
  final groupController = TextEditingController();
  final contactController = TextEditingController();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    restore();
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    groupController.text = prefs.getString(_groupKey) ?? '';
    contactController.text = prefs.getString(_contactKey) ?? '';
  }

  Future<void> save() async {
    setState(() => saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final groupSaved = await prefs.setString(
        _groupKey,
        groupController.text.trim(),
      );
      final contactSaved = await prefs.setString(
        _contactKey,
        contactController.text.trim(),
      );
      if (!groupSaved || !contactSaved) throw StateError('Ошибка записи');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Данные разработчика сохранены')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить данные')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    groupController.dispose();
    contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О разработчике')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ListTile(
          leading: Icon(Icons.person),
          title: Text('Анашкин Дмитрий Владимирович'),
          subtitle: Text('Разработчик'),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: groupController,
          decoration: const InputDecoration(
            labelText: 'Группа',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: contactController,
          decoration: const InputDecoration(
            labelText: 'Контакт',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: saving ? null : save,
          child: const Text('Сохранить'),
        ),
      ],
    ),
  );
}
