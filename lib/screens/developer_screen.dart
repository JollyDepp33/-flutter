import 'package:flutter/material.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('О разработчике')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.person),
          title: Text('Анашкин Дмитрий Владимирович'),
          subtitle: Text('Разработчик'),
        ),
        ListTile(
          leading: Icon(Icons.school_outlined),
          title: Text('Группа'),
          subtitle: Text('ИСТУ-23'),
        ),
        ListTile(
          leading: Icon(Icons.email_outlined),
          title: Text('Электронная почта'),
          subtitle: Text('anash.2019@mail.ru'),
        ),
        ListTile(
          leading: Icon(Icons.phone_outlined),
          title: Text('Телефон'),
          subtitle: Text('89145143376'),
        ),
      ],
    ),
  );
}
