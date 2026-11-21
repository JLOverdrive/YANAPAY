import 'package:material_ui/material_ui.dart';

import '../models/merchant_directory_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import 'community_home_screen.dart';
import 'merchant_location_screen.dart';

/// Compatibilidad con las rutas existentes mientras la pantalla 05 reemplaza
/// la vista provisional anterior.
class ProvisionalHomeScreen extends StatefulWidget {
  final UserModel user;

  const ProvisionalHomeScreen({super.key, required this.user});

  @override
  State<ProvisionalHomeScreen> createState() => _ProvisionalHomeScreenState();
}

class _ProvisionalHomeScreenState extends State<ProvisionalHomeScreen> {
  final _repository = PublicationRepository();
  bool _promptShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _checkMerchantLocation(),
    );
  }

  Future<void> _checkMerchantLocation() async {
    if (!widget.user.isMerchant || _promptShown) return;
    MerchantDirectoryModel? profile;
    try {
      profile = await _repository.getMerchantProfile(widget.user.id);
    } catch (error) {
      debugPrint('[YANAPAY LOCATION] pending check error: $error');
      return;
    }
    if (!mounted || _promptShown || profile?.hasLocation == true) return;
    _promptShown = true;
    final shouldConfigure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configura tu establecimiento'),
        content: const Text(
          'Para publicar y aparecer correctamente en el mapa comunitario, '
          'registra la ubicación de tu establecimiento.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Configurar'),
          ),
        ],
      ),
    );
    if (shouldConfigure == true && mounted) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MerchantLocationScreen(merchant: widget.user),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommunityHomeScreen(user: widget.user);
  }
}
