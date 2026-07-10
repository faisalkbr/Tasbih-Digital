import 'zikir.dart';

/// Satu sesi zikir yang disimpan pengguna (mis. "Subhanallah 33/33").
/// Memakai [JsonSerializable] mixin untuk konversi ke/dari Map — struktur
/// Map ini yang dikirim ke Supabase maupun shared_preferences.
class ZikirSession with JsonSerializable {
  final String? id; // id baris di Supabase (null kalau dari lokal)
  final String name;
  final int count;
  final int target;
  final DateTime createdAt;

  ZikirSession({
    this.id,
    required this.name,
    required this.count,
    required this.target,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Getter turunan (computed property).
  bool get selesai => count >= target;

  double get progress {
    if (target <= 0) return 0;
    final p = count / target;
    return p.clamp(0.0, 1.0);
  }

  @override
  Map<String, dynamic> toMap() => {
        'name': name,
        'count': count,
        'target': target,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory ZikirSession.fromMap(Map<String, dynamic> map, {String? id}) =>
      ZikirSession(
        id: id,
        name: (map['name'] ?? 'Zikir') as String,
        count: (map['count'] ?? 0) as int,
        target: (map['target'] ?? 33) as int,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAt'] ?? 0) as int,
        ),
      );
}
