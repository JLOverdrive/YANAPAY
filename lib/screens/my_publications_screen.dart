import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';

/// Consulta las publicaciones propias y permite agotar las disponibles del comerciante.
class MyPublicationsScreen extends StatelessWidget {
  final UserModel user;
  final _repository = PublicationRepository();

  MyPublicationsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Mis publicaciones')),
      body: StreamBuilder<List<PublicationModel>>(
        stream: _repository.watchOwnPublications(user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudieron consultar tus publicaciones.'),
            );
          }
          final items = snapshot.data ?? const <PublicationModel>[];
          if (items.isEmpty) {
            return const Center(
              child: Text('Todavía no tienes publicaciones.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _card(context, items[index]),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, PublicationModel item) {
    final canExhaust =
        user.isMerchant &&
        item.merchantUid == user.id &&
        item.status == PublicationModel.statusAvailable;
    final canExhaustDonation =
        user.isDonor &&
        item.kind == PublicationModel.kindDirectDonation &&
        item.authorUid == user.id &&
        item.status == PublicationModel.statusAvailable;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.darkCoffee,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _kindLabel(item.kind),
            style: const TextStyle(color: AppColors.deepGreen),
          ),
          const SizedBox(height: 4),
          Text(
            'Estado: ${item.status} · Cantidad: ${item.quantityAvailable}',
            style: const TextStyle(color: AppColors.softCoffee),
          ),
          if (item.rejectionReason != null) ...[
            const SizedBox(height: 5),
            Text(
              'Motivo: ${item.rejectionReason}',
              style: const TextStyle(color: AppColors.error),
            ),
          ],
          if (canExhaust || canExhaustDonation) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => canExhaust
                    ? _exhaust(context, item)
                    : _exhaustDonation(context, item),
                child: const Text('Marcar agotado'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _kindLabel(String kind) {
    switch (kind) {
      case PublicationModel.kindDiscount:
        return 'Descuento';
      case PublicationModel.kindDirectDonation:
        return 'Donación directa';
      default:
        return 'Víveres prepagados';
    }
  }

  Future<void> _exhaust(BuildContext context, PublicationModel item) async {
    try {
      await _repository.markExhausted(contribution: item, merchant: user);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Publicación marcada como agotada.'),
            backgroundColor: AppColors.deepGreen,
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _exhaustDonation(
    BuildContext context,
    PublicationModel item,
  ) async {
    try {
      await _repository.markDirectDonationExhausted(
        publication: item,
        donor: user,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Donación marcada como agotada.'),
            backgroundColor: AppColors.deepGreen,
          ),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
