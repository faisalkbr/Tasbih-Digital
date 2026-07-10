# Tasbihku — Setup & Cara Menjalankan

Aplikasi tasbih digital + arah kiblat untuk **Proyek Individu Mobile Programming**.

> **Penting:** aplikasi ini dibuat agar **tetap bisa jalan walau Supabase belum kamu setup**
> (otomatis fallback ke penyimpanan lokal). Jadi kamu bisa langsung `flutter run` untuk
> screenshot dulu, lalu pasang Supabase belakangan untuk memenuhi materi TM-14.

---

## 1. Buat project & pasang file

```bash
flutter create tasbihku
cd tasbihku
```

Lalu **timpa** folder `lib/` dan file `pubspec.yaml` dengan yang ada di paket ini.

## 2. Pasang dependency (cara paling aman — versi auto)

```bash
flutter pub add supabase_flutter flutter_qiblah geolocator shared_preferences
flutter pub get
```

> Kalau ada bentrok versi, jalankan `flutter pub upgrade`.

## 3. Izin lokasi (Android) — untuk fitur kiblat

Buka `android/app/src/main/AndroidManifest.xml`, tambahkan **di dalam** `<manifest ...>`
(di atas tag `<application>`):

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

Pastikan `android/app/build.gradle` (atau `build.gradle.kts`) memakai **minSdk 23**:

```gradle
defaultConfig {
    minSdkVersion 23
}
```

(iOS opsional: tambahkan `NSLocationWhenInUseUsageDescription` di `ios/Runner/Info.plist`.)

## 4. Jalankan (mode lokal dulu, tanpa Firebase)

```bash
flutter run
```

Aplikasi langsung bisa dipakai. Data SIMPAN masuk ke penyimpanan lokal.
**Silakan ambil screenshot sekarang** (lihat checklist di bawah).

---

## 5. Aktifkan Supabase (untuk materi TM-14 Akses Data)

1. Buka <https://supabase.com/dashboard> → **New project** (gratis).
2. Setelah project siap, buka **SQL Editor** → *New query* → jalankan skrip
   pembuatan tabel `sessions` di bawah.
3. Buka **Settings → API**, salin **Project URL** dan **anon public key**.
4. Buka `lib/main.
5. dart`, isi 2 konstanta ini dengan nilai dari langkah 3:

   ```dart
   const String supabaseUrl = 'https://YOUR-PROJECT.supabase.co';
   const String supabaseAnonKey = 'YOUR-ANON-KEY';
   ```
6. `flutter run` lagi. Sekarang data SIMPAN tersimpan ke **Supabase**
   (tabel `sessions`). Screenshot halaman **Zikir Saya** + tampilan data
   di **Table Editor** Supabase untuk bukti di laporan.

Skrip tabel `sessions` (jalankan di **SQL Editor**):

```sql
create table public.sessions (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  count int not null,
  target int not null,
  "createdAt" bigint not null
);

-- Demo cepat: izinkan akses via anon key (cukup untuk tugas kuliah).
-- Untuk produksi, ganti dengan policy yang lebih ketat.
alter table public.sessions enable row level security;

create policy "demo allow all"
  on public.sessions
  for all
  using (true)
  with check (true);
```

> Kolom `"createdAt"` sengaja diberi tanda kutip agar tetap camelCase dan cocok
> dengan struktur `toMap()` di kode (menyimpan `millisecondsSinceEpoch`).

---

## Checklist screenshot untuk laporan

Ambil minimal ini (buat halaman "Deskripsi Aplikasi"):

1. **Halaman utama** — tampilan tasbih + LCD angka.
2. **Setelah menghitung** — LCD menunjukkan angka (mis. 33) + progress bar penuh + snackbar target tercapai.
3. **Dialog SIMPAN** — form nama zikir & target (perlihatkan juga pesan validasi: kosongkan nama lalu tekan Simpan).
4. **Zikir Saya** — daftar zikir tersimpan.
5. **Arah Kiblat** — kompas dengan jarum kiblat.
6. **Pilih Zikir** (ikon puzzle) — bottom sheet preset.
7. **Pengaturan** (ikon gear) — toggle getar & mode gelap.
8. (Kalau Firebase aktif) **Firebase Console** — data collection `sessions`.

---

## Peta materi kuliah → kode (untuk bagian 3b laporan)

| Minggu | Materi | Diterapkan di |
|---|---|---|
| 4 | Arsitektur Flutter (Widget Tree) | `main.dart`: `main()` → `runApp` → `MaterialApp` |
| 5 | Dart: sintaks & tipe data | `models/` — String, int, double, List, Map, null-safety |
| 6 | OOP (class, inheritance, mixin) | `models/zikir.dart` (abstract `ZikirBase`, mixin `JsonSerializable`, subclass `Zikir`) |
| 8 | Stateless vs Stateful | `HomeScreen` (Stateful) vs `ZikirCard`, `SevenSegmentDisplay` (Stateless) |
| 9 | Layout (Row, Column, Container, Scaffold, Stack) | `home_screen.dart` `_buildDevice()` |
| 10 | Navigasi & Routing | named routes di `main.dart`, `Navigator.pushNamed`, kirim balik data via `Navigator.pop(context, session)` |
| 11 | Form, Input, Validasi | dialog SIMPAN di `home_screen.dart` (`Form` + `validator`) |
| 12 | State Management (setState) | counter & toggle di `home_screen.dart`, `settings_screen.dart` |
| 14 | Akses Data (Supabase) | `services/zikir_repository.dart` (Supabase / Postgres) |
| Otodidak | CustomPainter, sensor kompas+GPS, shared_preferences, haptic | `seven_segment_display.dart`, `qibla_screen.dart`, `app_settings.dart` |
