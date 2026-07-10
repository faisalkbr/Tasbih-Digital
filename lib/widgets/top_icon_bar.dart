import 'package:flutter/material.dart';
import '../theme.dart';

/// Baris 4 tombol bundar hijau di bagian atas (mengikuti desain referensi).
class TopIconBar extends StatelessWidget {
  final VoidCallback onStar;
  final VoidCallback onInfo;
  final VoidCallback onSettings;
  final VoidCallback onPuzzle;

  const TopIconBar({
    super.key,
    required this.onStar,
    required this.onInfo,
    required this.onSettings,
    required this.onPuzzle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _CircleButton(icon: Icons.star, tooltip: 'Zikir Saya', onTap: onStar),
        _CircleButton(
            icon: Icons.info_outline, tooltip: 'Tentang', onTap: onInfo),
        _CircleButton(
            icon: Icons.settings, tooltip: 'Pengaturan', onTap: onSettings),
        _CircleButton(
            icon: Icons.extension, tooltip: 'Pilih Zikir', onTap: onPuzzle),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: kPrimaryGreen,
        shape: const CircleBorder(),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}
