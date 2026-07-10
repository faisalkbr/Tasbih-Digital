import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';

import '../theme.dart';

/// Pencari Arah Kiblat menggunakan sensor kompas + GPS (package flutter_qiblah).
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  @override
  void dispose() {
    FlutterQiblah().dispose();
    super.dispose();
  }

  Future<void> _mintaIzin() async {
    await FlutterQiblah.requestPermissions();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Arah Kiblat')),
      body: FutureBuilder<LocationStatus>(
        future: FlutterQiblah.checkLocationStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return _pesan(
                Icons.error_outline, 'Tidak dapat membaca status lokasi.');
          }
          final status = snapshot.data!;
          if (!status.enabled) {
            return _pesan(
              Icons.location_off,
              'GPS/Lokasi belum aktif. Aktifkan lokasi HP lalu coba lagi.',
              actionLabel: 'Coba Lagi',
              onAction: () => setState(() {}),
            );
          }
          switch (status.status) {
            case LocationPermission.always:
            case LocationPermission.whileInUse:
              return _kompas();
            case LocationPermission.denied:
            case LocationPermission.unableToDetermine:
              return _pesan(
                Icons.location_disabled,
                'Aplikasi butuh izin lokasi untuk menghitung arah kiblat.',
                actionLabel: 'Beri Izin',
                onAction: _mintaIzin,
              );
            case LocationPermission.deniedForever:
              return _pesan(
                Icons.block,
                'Izin lokasi ditolak permanen. Aktifkan lewat '
                'Pengaturan > Aplikasi > Izin.',
              );
          }
        },
      ),
    );
  }

  Widget _kompas() {
    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final q = snapshot.data!;
        final dialAngle = -q.direction * (math.pi / 180);
        final needleAngle = (q.qiblah - q.direction) * (math.pi / 180);
        final selisih = ((q.qiblah - q.direction) % 360).abs();
        final terarah = selisih < 5 || selisih > 355;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                terarah
                    ? 'Anda menghadap kiblat 🕋'
                    : 'Putar HP sampai panah mengarah ke atas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: terarah ? kPrimaryGreen : null,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 280,
                height: 280,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Piringan kompas (berputar mengikuti arah utara)
                    Transform.rotate(
                      angle: dialAngle,
                      child: _dial(),
                    ),
                    // Jarum menuju kiblat
                    Transform.rotate(
                      angle: needleAngle,
                      child: _jarum(terarah),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Arah kiblat: ${q.qiblah.toStringAsFixed(1)}° dari Utara'),
              Text('Arah HP saat ini: ${q.direction.toStringAsFixed(1)}°'),
            ],
          ),
        );
      },
    );
  }

  Widget _dial() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: kPrimaryGreen, width: 3),
        color: Colors.black12,
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Align(alignment: Alignment.topCenter, child: _MataAngin('N')),
          Align(alignment: Alignment.centerRight, child: _MataAngin('E')),
          Align(alignment: Alignment.bottomCenter, child: _MataAngin('S')),
          Align(alignment: Alignment.centerLeft, child: _MataAngin('W')),
        ],
      ),
    );
  }

  Widget _jarum(bool terarah) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const Text('🕋', style: TextStyle(fontSize: 30)),
        Icon(
          Icons.navigation,
          size: 90,
          color: terarah ? kPrimaryGreen : Colors.redAccent,
        ),
      ],
    );
  }

  Widget _pesan(IconData icon, String teks,
      {String? actionLabel, VoidCallback? onAction}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(teks, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ],
        ),
      ),
    );
  }
}

class _MataAngin extends StatelessWidget {
  final String label;
  const _MataAngin(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: label == 'N' ? kPrimaryGreen : Colors.grey,
        ),
      ),
    );
  }
}
