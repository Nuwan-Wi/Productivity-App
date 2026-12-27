import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/sync/services/sync_manager.dart';
import '../screens/sync_setup_screen.dart';

class SyncStatusWidget extends StatelessWidget {
  const SyncStatusWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncManager>(
      builder: (context, syncManager, _) {
        if (!syncManager.isSignedIn) {
          return Card(
            margin: const EdgeInsets.all(16),
            color: Colors.blue.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.blue),
                  const SizedBox(height: 8),
                  const Text(
                    'Sync is not enabled',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Enable sync to backup your data',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SyncSetupScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.cloud_sync),
                    label: const Text('Enable Sync'),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      syncManager.isSyncing
                          ? Icons.sync
                          : Icons.cloud_done,
                      color: syncManager.isSyncing
                          ? Colors.blue
                          : Colors.green,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            syncManager.isSyncing
                                ? 'Syncing...'
                                : 'Sync enabled',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (syncManager.lastSyncTime != null)
                            Text(
                              'Last synced: ${_formatTimestamp(syncManager.lastSyncTime!)}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          if (syncManager.syncError != null)
                            Text(
                              syncManager.syncError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (!syncManager.isSyncing)
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => syncManager.syncNow(),
                        tooltip: 'Sync now',
                      ),
                  ],
                ),
                if (syncManager.getCurrentUserEmail() != null) ...[
                  const Divider(),
                  Row(
                    children: [
                      const Icon(Icons.account_circle, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          syncManager.getCurrentUserEmail()!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}