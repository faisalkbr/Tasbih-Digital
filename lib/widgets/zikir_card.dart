import 'package:flutter/material.dart';
import '../models/zikir_session.dart';
import '../theme.dart';

/// Kartu untuk satu sesi zikir tersimpan (StatelessWidget).
class ZikirCard extends StatelessWidget {
  final ZikirSession session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ZikirCard({
    super.key,
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  String _formatTanggal(DateTime d) {
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(d.day)}/${dua(d.month)}/${d.year}  ${dua(d.hour)}:${dua(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: session.selesai ? kPrimaryGreen : Colors.grey,
          child: Icon(
            session.selesai ? Icons.check : Icons.timelapse,
            color: Colors.white,
          ),
        ),
        title: Text(
          session.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${session.count} / ${session.target}  •  '
                '${_formatTanggal(session.createdAt)}'),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: session.progress,
                minHeight: 6,
                backgroundColor: Colors.grey.withValues(alpha: 0.3),
                color: kPrimaryGreen,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
