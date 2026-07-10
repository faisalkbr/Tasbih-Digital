import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/app_settings.dart';
import 'services/zikir_repository.dart';
import 'theme.dart';
import 'screens/home_screen.dart';
import 'screens/zikir_saya_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/settings_screen.dart';

// Isi dengan kredensial project Supabase kamu (Settings -> API di dashboard).
// Selama masih berupa placeholder di bawah, aplikasi otomatis pakai
// penyimpanan lokal (shared_preferences).
const String supabaseUrl = 'https://bvwtfndiiyyoofzqnmmt.supabase.co';
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ2d3RmbmRpaXl5b29menFubW10Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODM2OTU3NjYsImV4cCI6MjA5OTI3MTc2Nn0.loeEah1OzwWGFdXK72KKHxidqNDAH7Ua8TARQ2H9YA4';

/// Notifier untuk mode gelap/terang agar tema bisa berganti seketika.
// ===========================================================================
// TM-4  Arsitektur Flutter: main() -> runApp() -> MaterialApp -> Widget Tree
// ===========================================================================
final ValueNotifier<bool> darkModeNotifier = ValueNotifier<bool>(true);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppSettings.load();
  darkModeNotifier.value = AppSettings.darkMode;

  // Coba inisialisasi Supabase (TM-14 Akses Data).
  // Bila belum dikonfigurasi, aplikasi tetap jalan dengan penyimpanan lokal.
  final bool supabaseConfigured =
      !supabaseUrl.contains('YOUR-PROJECT') &&
      !supabaseAnonKey.contains('YOUR-ANON-KEY');
  if (supabaseConfigured) {
    try {
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
      ZikirRepository.supabaseReady = true;
    } catch (e) {
      ZikirRepository.supabaseReady = false;
      debugPrint('Supabase belum siap -> pakai penyimpanan lokal. ($e)');
    }
  }

  runApp(const TasbihApp());
}

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDark, _) {
        return MaterialApp(
          title: 'Tasbihku',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          initialRoute: '/',
          routes: {
            '/': (_) => const HomeScreen(),
            '/zikir-saya': (_) => const ZikirSayaScreen(),
            '/qibla': (_) => const QiblaScreen(),
            '/settings': (_) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
