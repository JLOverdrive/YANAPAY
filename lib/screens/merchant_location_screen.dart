import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/merchant_directory_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/location_picker.dart';

class MerchantLocationScreen extends StatefulWidget {
  final UserModel merchant;

  const MerchantLocationScreen({super.key, required this.merchant});

  @override
  State<MerchantLocationScreen> createState() => _MerchantLocationScreenState();
}

class _MerchantLocationScreenState extends State<MerchantLocationScreen> {
  final _repository = PublicationRepository();
  final _address = TextEditingController();
  String _establishmentName = '';
  String _community = 'Sisid';
  LatLng? _location;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    debugPrint('[YANAPAY LOCATION] merchant screen init');
    try {
      final profile = await _repository.getMerchantProfile(widget.merchant.id);
      debugPrint(
        '[YANAPAY LOCATION] profile loaded: exists=${profile != null}, '
        'hasLocation=${profile?.hasLocation ?? false}',
      );
      if (profile != null && mounted) _applyProfile(profile);
    } catch (error) {
      debugPrint('[YANAPAY LOCATION] profile load error: $error');
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyProfile(MerchantDirectoryModel profile) {
    _establishmentName = profile.establishmentName;
    _community = profile.community;
    _address.text = profile.address;
    if (profile.hasLocation) {
      _location = LatLng(profile.latitude!, profile.longitude!);
    }
  }

  Future<void> _save() async {
    debugPrint(
      '[YANAPAY LOCATION] save requested: '
      'selected=${_location != null}, address=${_address.text.trim().isNotEmpty}',
    );
    if (_saving || _location == null || _address.text.trim().isEmpty) {
      setState(
        () => _error = 'Selecciona una ubicación y escribe una referencia.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repository.upsertOwnMerchantProfile(
        merchant: widget.merchant,
        establishmentName: _establishmentName.isEmpty
            ? widget.merchant.name
            : _establishmentName,
        community: _community,
        address: _address.text,
        isEnabled: true,
        latitude: _location!.latitude,
        longitude: _location!.longitude,
      );
      debugPrint('[YANAPAY LOCATION] merchant location saved');
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('[YANAPAY LOCATION] save error: $error');
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Ubicación del establecimiento')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Selecciona dónde se encuentra tu establecimiento.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.softCoffee,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_error != null)
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    TextField(
                      controller: _address,
                      decoration: const InputDecoration(
                        labelText: 'Dirección o referencia',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LocationPicker(
                      initialLocation: _location,
                      onChanged: (location) =>
                          setState(() => _location = location),
                      onError: (message) => setState(() => _error = message),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const CircularProgressIndicator(strokeWidth: 2)
                            : const Text('Guardar ubicación'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
