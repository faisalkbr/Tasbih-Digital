import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/zikir.dart';
import '../models/zikir_session.dart';
import '../services/app_settings.dart';
import '../services/zikir_repository.dart';
import '../theme.dart';
import '../widgets/seven_segment_display.dart';
import '../widgets/top_icon_bar.dart';

// ===========================================================================
// TM-8  Stateless vs Stateful  -> layar ini Stateful (jumlah hitungan berubah)
// TM-9  Layout (Scaffold, Column, Row, Container, Stack)
// TM-10 Navigasi & Routing (pushNamed ke layar lain)
// TM-11 Form & Validasi (dialog Simpan)
// TM-12 State Management dasar (setState)
// ===========================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ZikirRepository _repo = ZikirRepository();

  int _count = 0;
  Zikir _current = Zikir.presets.first;

  // ---- Logika counter (setState) ----
  void _increment() {
    setState(() => _count++);
    if (AppSettings.getar) HapticFeedback.mediumImpact();
    if (_count == _current.target) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: kPrimaryGreen,
          content: Text('MasyaAllah — target ${_current.target} tercapai 🤲'),
        ),
      );
    }
  }

  void _reset() {
    setState(() => _count = 0);
    HapticFeedback.selectionClick();
  }

  void _pilihPreset(Zikir z) {
    setState(() {
      _current = z;
      _count = 0;
    });
  }

  // ---- Navigasi ----
  Future<void> _bukaZikirSaya() async {
    final result = await Navigator.pushNamed(context, '/zikir-saya');
    if (result is ZikirSession) {
      setState(() {
        _current = Zikir(name: result.name, arabic: '', target: result.target);
        _count = result.count;
      });
    }
  }

  // ---- TM-11: Form + Validasi (dialog Simpan) ----
  Future<void> _bukaDialogSimpan() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: _current.name);
    final targetCtrl = TextEditingController(text: _current.target.toString());
    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Simpan Zikir'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Zikir',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Nama zikir tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) {
                      return 'Target harus angka lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text('Jumlah tersimpan: $_count',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final session = ZikirSession(
                    name: nameCtrl.text.trim(),
                    count: _count,
                    target: int.parse(targetCtrl.text),
                  );
                  await _repo.saveSession(session);
                  Navigator.pop(dialogContext);
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Zikir berhasil disimpan')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _tampilkanTentang() {
    showAboutDialog(
      context: context,
      applicationName: 'Tasbihku',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.brightness_7, color: kPrimaryGreen),
      children: const [
        Text('Aplikasi tasbih digital dengan penghitung zikir, '
            'penyimpanan data (Supabase), dan pencari arah kiblat.\n\n'
            'Proyek Individu — Mobile Programming.'),
      ],
    );
  }

  void _bukaPickerPreset() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Pilih Zikir',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ...Zikir.presets.map(
                (z) => ListTile(
                  title: Text(z.name),
                  subtitle: Text(z.arabic,
                      style: const TextStyle(fontSize: 16)),
                  trailing: Text('target ${z.target}'),
                  onTap: () {
                    _pilihPreset(z);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TopIconBar(
                onStar: _bukaZikirSaya,
                onInfo: _tampilkanTentang,
                onSettings: () => Navigator.pushNamed(context, '/settings'),
                onPuzzle: _bukaPickerPreset,
              ),
              Expanded(child: Center(child: _buildDevice())),
              // ---- Fitur baru: Arah Kiblat (di atas Simpan & Zikir Saya) ----
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/qibla'),
                  icon: const Icon(Icons.explore),
                  label: const Text('ARAH KIBLAT'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimaryGreen,
                    side: const BorderSide(color: kPrimaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _bukaDialogSimpan,
                      child: const Text('SIMPAN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _bukaZikirSaya,
                      child: const Text('ZIKIR SAYA'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  /// "Badan" tasbih fisik: LCD + tombol reset + tombol besar untuk menghitung.
  Widget _buildDevice() {
    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        decoration: BoxDecoration(
          color: kDeviceBlack,
          borderRadius: BorderRadius.circular(90),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _current.name,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _current.arabic,
              style: const TextStyle(color: Colors.white54, fontSize: 16),
            ),
            const SizedBox(height: 16),
            // ---- LCD ----
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: kLcdGreen,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black26, width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'DIGITAL TASBIH',
                    style: TextStyle(
                      color: kLcdSegmentOn,
                      fontSize: 9,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SevenSegmentDisplay(value: _count),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _current.target == 0
                      ? 0
                      : (_count / _current.target).clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: Colors.white24,
                  color: kPrimaryGreen,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // ---- Tombol reset (kecil) + tombol hitung (besar) ----
            Stack(
              alignment: Alignment.center,
              children: [
                _buildTombolBesar(),
                Positioned(
                  right: 0,
                  top: 0,
                  child: _buildTombolReset(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTombolBesar() {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _increment,
        child: Container(
          width: 130,
          height: 130,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Colors.white, Color(0xFFCFCFCF)],
              center: Alignment(-0.3, -0.3),
              radius: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTombolReset() {
    return Material(
      color: const Color(0xFFDADADA),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _reset,
        child: const Padding(
          padding: EdgeInsets.all(8),
          child: Icon(Icons.refresh, size: 20, color: Colors.black87),
        ),
      ),
    );
  }
}
