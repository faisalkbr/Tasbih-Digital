import 'package:flutter/material.dart';

import '../models/zikir_session.dart';
import '../services/zikir_repository.dart';
import '../widgets/zikir_card.dart';

/// Daftar zikir tersimpan — data diambil dari [ZikirRepository]
/// (Supabase, atau lokal bila Supabase belum dikonfigurasi).
class ZikirSayaScreen extends StatefulWidget {
  const ZikirSayaScreen({super.key});

  @override
  State<ZikirSayaScreen> createState() => _ZikirSayaScreenState();
}

class _ZikirSayaScreenState extends State<ZikirSayaScreen> {
  final ZikirRepository _repo = ZikirRepository();
  late Future<List<ZikirSession>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getSessions();
  }

  void _refresh() {
    setState(() {
      _future = _repo.getSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zikir Saya'),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<ZikirSession>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }
          final sessions = snapshot.data ?? <ZikirSession>[];
          if (sessions.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada zikir tersimpan.\n'
                  'Tekan tombol SIMPAN di halaman utama untuk menyimpan.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final s = sessions[index];
              return ZikirCard(
                session: s,
                onTap: () => Navigator.pop(context, s),
                onDelete: () async {
                  await _repo.deleteSession(s);
                  _refresh();
                },
              );
            },
          );
        },
      ),
    );
  }
}
