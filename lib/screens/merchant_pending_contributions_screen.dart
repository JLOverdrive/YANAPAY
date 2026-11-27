import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';

/// Solicitudes y aportes prepagados vinculados al comercio del usuario.
class MerchantPendingContributionsScreen extends StatefulWidget {
  final UserModel user;

  const MerchantPendingContributionsScreen({super.key, required this.user});

  @override
  State<MerchantPendingContributionsScreen> createState() =>
      _MerchantPendingContributionsScreenState();
}

class _MerchantPendingContributionsScreenState
    extends State<MerchantPendingContributionsScreen> {
  final _repository = PublicationRepository();
  String? _busyId;

  Future<void> _confirm(PublicationModel item) async {
    await _runAction(
      item.id,
      () => _repository.confirmContribution(
        contribution: item,
        merchant: widget.user,
      ),
    );
  }

  Future<void> _cancel(PublicationModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar aporte'),
        content: const Text(
          '¿Deseas eliminar este registro de víveres prepagados? '
          'Esta acción no podrá deshacerse.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Volver'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar aporte'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _runAction(
        item.id,
        () => _repository.cancelPendingContribution(
          contribution: item,
          actor: widget.user,
        ),
      );
    }
  }

  Future<void> _exhaust(PublicationModel item) async {
    await _runAction(
      item.id,
      () =>
          _repository.markExhausted(contribution: item, merchant: widget.user),
    );
  }

  Future<void> _runAction(String id, Future<void> Function() action) async {
    setState(() => _busyId = id);
    try {
      await action();
      if (mounted) _message('Estado actualizado.');
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Aportes por confirmar'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: StreamBuilder<List<PublicationModel>>(
        stream: _repository.watchMerchantContributions(widget.user.id),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return _stateMessage(snapshot.error.toString());
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return _stateMessage('No tienes aportes registrados todavía.');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _buildCard(items[index]),
          );
        },
      ),
    );
  }

  Widget _buildCard(PublicationModel item) {
    final isPending = item.status == PublicationModel.statusPending;
    final isAvailable = item.status == PublicationModel.statusAvailable;
    final busy = _busyId == item.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (item.secureUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      item.secureUrl!,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  const Icon(
                    Icons.shopping_basket_outlined,
                    size: 52,
                    color: AppColors.deepGreen,
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Cantidad: ${item.quantityInitial}',
                        style: const TextStyle(color: AppColors.softCoffee),
                      ),
                      Text(
                        'Registrado por: ${item.authorName}',
                        style: const TextStyle(color: AppColors.softCoffee),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(item.products, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 8),
            _StatusChip(status: item.status),
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : () => _cancel(item),
                      child: const Text('Eliminar aporte'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: busy ? null : () => _confirm(item),
                      child: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Confirmar recepción'),
                    ),
                  ),
                ],
              ),
            ],
            if (isAvailable) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: busy ? null : () => _exhaust(item),
                  child: const Text('Marcar como agotado'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stateMessage(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      PublicationModel.statusPending => 'Pendiente de confirmación',
      PublicationModel.statusAvailable => 'Disponible',
      PublicationModel.statusExhausted => 'Agotado',
      PublicationModel.statusCancelled =>
        'Eliminado; revisar y registrar nuevamente',
      PublicationModel.statusRejected => 'Rechazado',
      _ => status,
    };
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.deepGreen,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
