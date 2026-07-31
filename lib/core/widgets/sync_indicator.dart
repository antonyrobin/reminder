import 'package:flutter/material.dart';
import '../constants/app_enums.dart';

class SyncIndicator extends StatelessWidget {
  final SyncStatusState syncStatus;
  final bool isOnline;
  final VoidCallback? onSyncTap;

  const SyncIndicator({
    super.key,
    required this.syncStatus,
    required this.isOnline,
    this.onSyncTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    IconData icon;
    String text;

    if (!isOnline) {
      bg = Colors.orange.shade700;
      icon = Icons.wifi_off_rounded;
      text = 'Offline Mode (Local Storage)';
    } else {
      switch (syncStatus) {
        case SyncStatusState.synced:
          bg = const Color(0xFF10B981);
          icon = Icons.cloud_done_rounded;
          text = 'Firebase Synced';
          break;
        case SyncStatusState.pendingSync:
          bg = Colors.amber.shade700;
          icon = Icons.cloud_queue_rounded;
          text = 'Pending Sync';
          break;
        case SyncStatusState.syncing:
          bg = Colors.blue.shade600;
          icon = Icons.sync_rounded;
          text = 'Syncing...';
          break;
        case SyncStatusState.error:
          bg = Colors.red.shade600;
          icon = Icons.cloud_off_rounded;
          text = 'Sync Issue';
          break;
      }
    }

    return GestureDetector(
      onTap: onSyncTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bg.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: bg),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: bg,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
