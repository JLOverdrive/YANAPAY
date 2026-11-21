import 'package:material_ui/material_ui.dart';

import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../services/notification_repository.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  final UserModel user;
  final _repository = NotificationRepository();

  NotificationsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Notificaciones')),
      body: StreamBuilder<List<NotificationModel>>(
        stream: _repository.watchForUser(user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('No se pudieron consultar las notificaciones.'));
          }
          final items = snapshot.data ?? const <NotificationModel>[];
          if (items.isEmpty) {
            return const Center(child: Text('No tienes notificaciones todavía.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _item(context, items[index]),
          );
        },
      ),
    );
  }

  Widget _item(BuildContext context, NotificationModel item) {
    return ListTile(
      tileColor: AppColors.lightCream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(
        item.read ? Icons.notifications_none_rounded : Icons.notifications_active_rounded,
        color: AppColors.deepGreen,
      ),
      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(item.message),
      onTap: item.read ? null : () => _markRead(context, item),
    );
  }

  Future<void> _markRead(BuildContext context, NotificationModel item) async {
    try {
      await _repository.markAsRead(uid: user.id, id: item.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se pudo actualizar la notificación.'),
        ));
      }
    }
  }
}
