import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';

/// Historial de aportes prepagados registrados por un donante.
class DonorContributionsScreen extends StatelessWidget {
  final UserModel user;

  const DonorContributionsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final repository = PublicationRepository();
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Mis aportes prepagados'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: StreamBuilder<List<PublicationModel>>(
        stream: repository.watchDonorContributions(user.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _message(snapshot.error.toString());
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty)
            return _message('Todavía no has registrado aportes.');
          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _ContributionCard(
              item: items[index],
              user: user,
              repository: repository,
            ),
          );
        },
      ),
    );
  }

  Widget _message(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class _ContributionCard extends StatefulWidget {
  final PublicationModel item;
  final UserModel user;
  final PublicationRepository repository;

  const _ContributionCard({
    required this.item,
    required this.user,
    required this.repository,
  });

  @override
  State<_ContributionCard> createState() => _ContributionCardState();
}

class _ContributionCardState extends State<_ContributionCard> {
  bool _busy = false;

  Future<void> _cancel() async {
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
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await widget.repository.cancelPendingContribution(
        contribution: widget.item,
        actor: widget.user,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aporte eliminado correctamente.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _report() async {
    final controller = TextEditingController();
    final message = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reportar problema'),
        content: TextField(
          controller: controller,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Describe el problema'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (message == null || message.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.repository.reportProblem(
        contribution: widget.item,
        reporter: widget.user,
        message: message,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte guardado para revisión.')),
        );
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Comercio: ${item.merchantName}',
              style: const TextStyle(color: AppColors.softCoffee),
            ),
            Text(
              'Cantidad: ${item.quantityInitial}',
              style: const TextStyle(color: AppColors.softCoffee),
            ),
            const SizedBox(height: 8),
            Text(
              _statusLabel(item.status),
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (item.status == PublicationModel.statusPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _cancel,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Eliminar aporte'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _report,
                      icon: const Icon(Icons.flag_outlined),
                      label: Text(_busy ? 'Guardando...' : 'Reportar problema'),
                    ),
                  ),
                ],
              )
            else
              OutlinedButton.icon(
                onPressed: _busy ? null : _report,
                icon: const Icon(Icons.flag_outlined),
                label: Text(_busy ? 'Guardando...' : 'Reportar problema'),
              ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) => switch (status) {
    PublicationModel.statusPending => 'Pendiente de confirmación',
    PublicationModel.statusAvailable => 'Disponible',
    PublicationModel.statusExhausted => 'Agotado',
    PublicationModel.statusCancelled =>
      'Eliminado; revisar y registrar nuevamente',
    PublicationModel.statusRejected => 'Rechazado',
    _ => status,
  };
}
