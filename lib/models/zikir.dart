// ===========================================================================
// TM-6  OOP pada Dart: class, object, inheritance, mixin
// TM-5  Bahasa Dart: tipe data (String, int, List, Map), null-safety
// ===========================================================================

/// MIXIN — dipakai ulang oleh beberapa class untuk kemampuan serialisasi.
/// (Contoh penerapan konsep *mixin* pada Dart.)
mixin JsonSerializable {
  Map<String, dynamic> toMap();
}

/// ABSTRACT CLASS sebagai superclass — tidak bisa di-instansiasi langsung.
/// Menyimpan atribut umum semua jenis zikir. (Contoh *inheritance*.)
abstract class ZikirBase with JsonSerializable {
  final String name;
  final int target;

  const ZikirBase({required this.name, required this.target});

  /// Getter yang bisa di-*override* oleh subclass.
  String get label => name;
}

/// SUBCLASS konkret dari [ZikirBase] — mewarisi name & target,
/// lalu menambahkan atribut [arabic].
class Zikir extends ZikirBase {
  final String arabic;

  const Zikir({
    required super.name,
    required this.arabic,
    required super.target,
  });

  @override
  String get label => '$name  •  target $target';

  @override
  Map<String, dynamic> toMap() => {
        'name': name,
        'arabic': arabic,
        'target': target,
      };

  factory Zikir.fromMap(Map<String, dynamic> map) => Zikir(
        name: (map['name'] ?? 'Zikir') as String,
        arabic: (map['arabic'] ?? '') as String,
        target: (map['target'] ?? 33) as int,
      );

  /// Daftar preset zikir (contoh penggunaan `List` + object konstan).
  static const List<Zikir> presets = <Zikir>[
    Zikir(name: 'Subhanallah', arabic: 'سُبْحَانَ اللّٰه', target: 33),
    Zikir(name: 'Alhamdulillah', arabic: 'اَلْحَمْدُ لِلّٰه', target: 33),
    Zikir(name: 'Allahu Akbar', arabic: 'اَللّٰهُ اَكْبَر', target: 34),
    Zikir(name: 'Astaghfirullah', arabic: 'أَسْتَغْفِرُ اللّٰه', target: 100),
    Zikir(name: 'La ilaha illallah', arabic: 'لَا إِلٰهَ إِلَّا اللّٰه', target: 100),
  ];
}
