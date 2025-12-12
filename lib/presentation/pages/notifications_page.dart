import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/notifications_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotifications();
    }
  }

  Future<void> _loadNotifications() async {
    final notifications = await NotificationsService.getNotifications();
    if (mounted) {
      setState(() => _notifications = notifications);
    }
  }

  Future<void> _markNotificationAsRead(int index) async {
    await NotificationsService.markAsRead(index);
    _loadNotifications();
  }

  Future<void> _clearAllNotifications() async {
    await NotificationsService.clearAll();
    _loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notificaciones',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No hay notificaciones',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_notifications.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notificaciones (${_notifications.length})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (_notifications.any((n) => n['read'] == false))
                          TextButton(
                            onPressed: _clearAllNotifications,
                            child: const Text('Limpiar todas'),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  ..._notifications.asMap().entries.map((entry) {
                    final index = entry.key;
                    final notif = entry.value;
                    final isRead = notif['read'] as bool? ?? false;
                    return _buildNotificationItem(
                      index: index,
                      title: notif['title'] as String? ?? 'Notificación',
                      message: notif['message'] as String? ?? '',
                      timestamp: notif['timestamp'] as String? ?? '',
                      isRead: isRead,
                      onRead: () => _markNotificationAsRead(index),
                    );
                  }),
                ],
              ),
            ),
    );
  }

  Widget _buildNotificationItem({
    required int index,
    required String title,
    required String message,
    required String timestamp,
    required bool isRead,
    required VoidCallback onRead,
  }) {
    String formatTime(String isoString) {
      try {
        final dt = DateTime.parse(isoString);
        final now = DateTime.now();
        final diff = now.difference(dt);

        if (diff.inMinutes < 1) {
          return 'Hace momentos';
        } else if (diff.inMinutes < 60) {
          return 'Hace ${diff.inMinutes} min';
        } else if (diff.inHours < 24) {
          return 'Hace ${diff.inHours} h';
        } else if (diff.inDays < 7) {
          return 'Hace ${diff.inDays} d';
        } else {
          return '${dt.day}/${dt.month}/${dt.year}';
        }
      } catch (e) {
        return timestamp;
      }
    }

    return GestureDetector(
      onTap: isRead ? null : onRead,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isRead ? AppColors.white : Colors.blue.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isRead ? Colors.grey.shade300 : AppColors.primary,
            width: isRead ? 1 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      decoration: isRead ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                if (!isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                decoration: isRead ? TextDecoration.lineThrough : null,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              formatTime(timestamp),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
