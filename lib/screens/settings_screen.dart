import 'package:flutter/material.dart';

import '../main.dart' show darkModeNotifier;
import '../services/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Getar saat menghitung'),
            subtitle: const Text('Umpan balik getar setiap tap tasbih'),
            value: AppSettings.getar,
            onChanged: (v) async {
              await AppSettings.setGetar(v);
              setState(() {});
            },
          ),
          SwitchListTile(
            title: const Text('Mode gelap'),
            subtitle: const Text('Tampilan gelap seperti tasbih fisik'),
            value: AppSettings.darkMode,
            onChanged: (v) async {
              await AppSettings.setDark(v);
              darkModeNotifier.value = v;
              setState(() {});
            },
          ),
          const Divider(),
          const ListTile(
            title: Text('Tentang Aplikasi'),
            subtitle: Text('Tasbihku v1.0.0 — Proyek Individu Mobile Programming'),
          ),
        ],
      ),
    );
  }
}
