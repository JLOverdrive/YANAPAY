import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/cloudinary_upload_result.dart';
import '../models/merchant_directory_model.dart';
import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/cloudinary_upload_service.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/image_picker_field.dart';

/// Formulario compartido para aportes prepagados de comerciantes y donantes.
class PrepaidSupplyFormScreen extends StatefulWidget {
  final UserModel user;

  const PrepaidSupplyFormScreen({super.key, required this.user});

  @override
  State<PrepaidSupplyFormScreen> createState() =>
      _PrepaidSupplyFormScreenState();
}

class _PrepaidSupplyFormScreenState extends State<PrepaidSupplyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _productsController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _repository = PublicationRepository();
  final _cloudinary = CloudinaryUploadService();

  List<MerchantDirectoryModel> _merchants = const [];
  MerchantDirectoryModel? _selectedMerchant;
  File? _image;
  bool _isLoadingMerchants = false;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isMerchant => widget.user.isMerchant;

  @override
  void initState() {
    super.initState();
    if (!_isMerchant) _loadMerchants();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _productsController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    _cloudinary.dispose();
    super.dispose();
  }

  Future<void> _loadMerchants() async {
    setState(() => _isLoadingMerchants = true);
    try {
      final merchants = await _repository.getEnabledMerchantProfiles(
        requireLocation: true,
      );
      if (mounted) setState(() => _merchants = merchants);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isLoadingMerchants = false);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final merchantUid = _isMerchant
        ? widget.user.id
        : _selectedMerchant?.merchantUid;
    final merchantName = _isMerchant
        ? widget.user.name
        : _selectedMerchant?.establishmentName;
    if (merchantUid == null || merchantName == null) {
      setState(() => _errorMessage = 'Selecciona el comercio asociado.');
      return;
    }
    if (_isMerchant && _image == null) {
      setState(() => _errorMessage = 'Agrega una fotografía de los alimentos.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      CloudinaryUploadResult? uploadResult;
      if (_image != null) {
        uploadResult = await _cloudinary.uploadImage(_image!);
      }

      final quantity = int.parse(_quantityController.text.trim());
      await _repository.createPrepaidContribution(
        author: widget.user,
        merchantUid: merchantUid,
        merchantName: merchantName,
        source: _isMerchant
            ? PublicationModel.sourceMerchant
            : PublicationModel.sourceDonor,
        title: _titleController.text,
        products: _productsController.text,
        quantity: quantity,
        description: _descriptionController.text,
        secureUrl: uploadResult?.secureUrl,
        publicId: uploadResult?.publicId,
        latitude: _isMerchant ? null : _selectedMerchant?.latitude,
        longitude: _isMerchant ? null : _selectedMerchant?.longitude,
        locationLabel: _isMerchant
            ? ''
            : ((_selectedMerchant?.address.isNotEmpty ?? false)
                  ? _selectedMerchant!.address
                  : _selectedMerchant?.community ?? ''),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isMerchant
                ? 'Aporte registrado y disponible para la comunidad.'
                : 'Aporte enviado para confirmación del comercio.',
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(
          _isMerchant
              ? 'Registrar víveres prepagados'
              : 'Registrar aporte prepagado',
        ),
        leading: IconButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isMerchant
                      ? 'Registra los alimentos recibidos en tu comercio.'
                      : 'Indica dónde dejaste los alimentos que ya fueron pagados.',
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.softCoffee,
                  ),
                ),
                const SizedBox(height: 18),
                if (_errorMessage != null) _buildError(),
                if (!_isMerchant) ...[
                  _label('Comercio asociado'),
                  if (_isLoadingMerchants)
                    const LinearProgressIndicator()
                  else
                    DropdownButtonFormField<MerchantDirectoryModel>(
                      initialValue: _selectedMerchant,
                      isExpanded: true,
                      decoration: _decoration(
                        'Selecciona un comercio',
                        Icons.storefront_outlined,
                      ),
                      items: _merchants
                          .map(
                            (merchant) => DropdownMenuItem(
                              value: merchant,
                              child: Text(
                                '${merchant.establishmentName} · ${merchant.community}',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) =>
                                setState(() => _selectedMerchant = value),
                      validator: (_) => _selectedMerchant == null
                          ? 'Selecciona un comercio'
                          : null,
                    ),
                  const SizedBox(height: 14),
                ],
                _label('Nombre del aporte'),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Ej. Canasta de verduras',
                    Icons.inventory_2_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa el nombre del aporte'
                      : null,
                ),
                const SizedBox(height: 14),
                _label('Productos incluidos'),
                TextFormField(
                  controller: _productsController,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Ej. papas, tomate y zanahoria',
                    Icons.shopping_basket_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Describe los productos incluidos'
                      : null,
                ),
                const SizedBox(height: 14),
                _label('Cantidad inicial'),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Ej. 10', Icons.numbers_rounded),
                  validator: (value) {
                    final quantity = int.tryParse(value?.trim() ?? '');
                    if (quantity == null || quantity <= 0)
                      return 'Ingresa una cantidad mayor a cero';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _label('Descripción o indicaciones'),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _decoration(
                    'Información para acercarse al comercio',
                    Icons.notes_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Agrega una descripción o indicación'
                      : null,
                ),
                const SizedBox(height: 18),
                _label(
                  _isMerchant
                      ? 'Fotografía de los alimentos'
                      : 'Fotografía opcional',
                ),
                ImagePickerField(
                  onChanged: (file) => setState(() => _image = file),
                  onError: (message) {
                    if (message != null && mounted)
                      setState(() => _errorMessage = message);
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _isMerchant
                                ? 'Registrar aporte recibido'
                                : 'Enviar para confirmación',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.darkCoffee,
      ),
    ),
  );

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.darkCoffee),
  );

  Widget _buildError() => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.error.withValues(alpha: .1),
      borderRadius: AppDimensions.borderRadiusSmall,
      border: Border.all(color: AppColors.error.withValues(alpha: .3)),
    ),
    child: Text(_errorMessage!, style: const TextStyle(color: AppColors.error)),
  );
}
