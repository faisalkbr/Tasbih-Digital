import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/zikir_session.dart';

// ===========================================================================
// TM-14  Akses Data — implementasi Supabase (Postgres / PostgREST).
//
// Repository ini menjadi satu-satunya pintu akses data aplikasi.
// Bila Supabase sudah dikonfigurasi -> data disimpan ke tabel `sessions` (cloud).
// Bila belum -> otomatis fallback ke shared_preferences (lokal), sehingga
// aplikasi tetap bisa dijalankan & di-screenshot lebih dulu.
// ===========================================================================
class ZikirRepository {
  /// Diset di main() setelah percobaan Supabase.initialize().
  static bool supabaseReady = false;

  static const String _table = 'sessions';
  static const String _prefsKey = 'local_sessions';

  SupabaseClient get _db => Supabase.instance.client;

  /// Simpan satu sesi zikir.
  Future<void> saveSession(ZikirSession session) async {
    if (supabaseReady) {
      try {
        await _db.from(_table).insert(session.toMap());
      } on PostgrestException catch (e) {
        debugPrint('SUPABASE INSERT GAGAL -> code=${e.code} '
            'message=${e.message} details=${e.details} hint=${e.hint}');
        rethrow;
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefsKey) ?? <String>[];
      list.add(jsonEncode(session.toMap()));
      await prefs.setStringList(_prefsKey, list);
    }
  }

  /// Ambil semua sesi zikir (terbaru di atas).
  Future<List<ZikirSession>> getSessions() async {
    if (supabaseReady) {
      final rows = await _db
          .from(_table)
          .select()
          .order('createdAt', ascending: false);
      return rows
          .map((row) => ZikirSession.fromMap(row, id: row['id']?.toString()))
          .toList();
    } else {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefsKey) ?? <String>[];
      final sessions = list
          .map((e) =>
              ZikirSession.fromMap(jsonDecode(e) as Map<String, dynamic>))
          .toList();
      sessions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return sessions;
    }
  }

  /// Hapus satu sesi zikir.
  Future<void> deleteSession(ZikirSession session) async {
    if (supabaseReady) {
      if (session.id != null) {
        await _db.from(_table).delete().eq('id', session.id!);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefsKey) ?? <String>[];
      final stamp = session.createdAt.millisecondsSinceEpoch;
      list.removeWhere((e) {
        final map = jsonDecode(e) as Map<String, dynamic>;
        return map['createdAt'] == stamp;
      });
      await prefs.setStringList(_prefsKey, list);
    }
  }
}
