import 'dart:io';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cloudinary_upload_result.dart';
import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/cloudinary_upload_service.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/image_picker_field.dart';
import '../widgets/location_picker.dart';

/// Formulario real reutilizable para descuentos y donaciones directas.
class PublicationFormScreen extends StatefulWidget {
  final UserModel user;
  final String kind;

  const PublicationFormScreen({
    super.key,
    required this.user,
    required this.kind,
  });

  @override
  State<PublicationFormScreen> createState() => _PublicationFormScreenState();
}

class _PublicationFormScreenState extends State<PublicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _products = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _description = TextEditingController();
  final _originalPrice = TextEditingController();
  final _discountPrice = TextEditingController();
  final _repository = PublicationRepository();
  final _cloudinary = CloudinaryUploadService();
  File? _image;
  LatLng? _location;
  final _locationLabel = TextEditingController();
  bool _saving = false;
  String? _error;

  bool get _isDiscount => widget.kind == PublicationModel.kindDiscount;

  @override
  void dispose() {
    _title.dispose();
    _products.dispose();
    _quantity.dispose();
    _description.dispose();
    _originalPrice.dispose();
    _discountPrice.dispose();
    _locationLabel.dispose();
    _cloudinary.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      CloudinaryUploadResult? upload;
      if (_image != null) upload = await _cloudinary.uploadImage(_image!);
      final quantity = int.parse(_quantity.text.trim());
      if (_isDiscount) {
        final originalPrice = double.parse(_originalPrice.text.trim());
        final discountPrice = double.parse(_discountPrice.text.trim());
        await _repository.createDiscount(
          merchant: widget.user,
          title: _title.text,
          products: _products.text,
          quantity: quantity,
          description: _description.text,
          originalPrice: originalPrice,
          discountPrice: discountPrice,
          secureUrl: upload?.secureUrl,
          publicId: upload?.publicId,
        );
      } else {
        if (_location == null) {
          throw 'Selecciona el punto de entrega en el mapa.';
        }
        await _repository.createDirectDonation(
          donor: widget.user,
          title: _title.text,
          products: _products.text,
          quantity: quantity,
          description: _description.text,
          latitude: _location!.latitude,
          longitude: _location!.longitude,
          locationLabel: _locationLabel.text,
          secureUrl: upload?.secureUrl,
          publicId: upload?.publicId,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isDiscount
                ? 'Descuento publicado para la comunidad.'
                : 'Donación publicada para la comunidad.',
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(_isDiscount ? 'Publicar descuento' : 'Publicar donación'),
        leading: IconButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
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
                  _isDiscount
                      ? 'Comparte una oferta real de tu establecimiento.'
                      : 'Comparte alimentos que puedan beneficiar a la comunidad.',
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.softCoffee,
                  ),
                ),
                const SizedBox(height: 18),
                if (_error != null) _errorBox(),
                _label(_isDiscount ? 'Producto' : 'Alimento'),
                TextFormField(
                  controller: _title,
                  decoration: _decoration(
                    _isDiscount
                        ? 'Ej. Tomate riñón'
                        : 'Ej. Canasta de alimentos',
                    Icons.inventory_2_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa el nombre'
                      : null,
                ),
                const SizedBox(height: 14),
                _label('Contenido'),
                TextFormField(
                  controller: _products,
                  decoration: _decoration(
                    'Ej. papas, tomate y zanahoria',
                    Icons.shopping_basket_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Describe los alimentos'
                      : null,
                ),
                const SizedBox(height: 14),
                if (_isDiscount) ...[
                  _label('Precio original'),
                  TextFormField(
                    controller: _originalPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _decoration(
                      r'Ej. 3.50',
                      Icons.attach_money_rounded,
                    ),
                    validator: _positivePriceValidator,
                  ),
                  const SizedBox(height: 14),
                  _label('Precio con descuento'),
                  TextFormField(
                    controller: _discountPrice,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: _decoration(
                      r'Ej. 2.50',
                      Icons.local_offer_outlined,
                    ),
                    validator: (value) {
                      final price = double.tryParse(value?.trim() ?? '');
                      final original = double.tryParse(
                        _originalPrice.text.trim(),
                      );
                      if (price == null || price <= 0)
                        return 'Ingresa un precio válido';
                      if (original != null && price >= original) {
                        return 'Debe ser menor que el precio original';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ],
                _label('Cantidad'),
                TextFormField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  decoration: _decoration('Ej. 10', Icons.numbers_rounded),
                  validator: (value) {
                    final number = int.tryParse(value?.trim() ?? '');
                    return number == null || number <= 0
                        ? 'Ingresa una cantidad mayor a cero'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                _label('Descripción'),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _decoration(
                    'Información para la comunidad',
                    Icons.notes_outlined,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Agrega una descripción'
                      : null,
                ),
                const SizedBox(height: 18),
                if (!_isDiscount) ...[
                  _label('Punto de entrega'),
                  TextFormField(
                    controller: _locationLabel,
                    decoration: _decoration(
                      'Referencia del lugar',
                      Icons.place_outlined,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Describe el punto de entrega'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  LocationPicker(
                    onChanged: (location) =>
                        setState(() => _location = location),
                    onError: (message) => setState(() => _error = message),
                  ),
                  const SizedBox(height: 18),
                ],
                _label('Fotografía opcional'),
                ImagePickerField(
                  onChanged: (file) => setState(() => _image = file),
                  onError: (message) {
                    if (message != null && mounted)
                      setState(() => _error = message);
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _isDiscount
                                ? 'Publicar descuento'
                                : 'Publicar donación',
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

  Widget _label(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      value,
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

  String? _positivePriceValidator(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    return price == null || price <= 0 ? 'Ingresa un precio válido' : null;
  }

  Widget _errorBox() => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.error.withValues(alpha: .1),
      borderRadius: AppDimensions.borderRadiusSmall,
      border: Border.all(color: AppColors.error.withValues(alpha: .3)),
    ),
    child: Text(_error!, style: const TextStyle(color: AppColors.error)),
  );
}
