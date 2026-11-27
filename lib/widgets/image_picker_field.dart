import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../theme/app_theme.dart';

/// Selector reutilizable para elegir y comprimir una fotografía de galería.
/// No inicia ninguna subida ni guarda archivos en Firestore.
class ImagePickerField extends StatefulWidget {
  final ValueChanged<File?> onChanged;
  final ValueChanged<String?>? onError;
  final int maxBytes;
  final int quality;

  const ImagePickerField({
    super.key,
    required this.onChanged,
    this.onError,
    this.maxBytes = 10 * 1024 * 1024,
    this.quality = 82,
  });

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedFile;
  String? _errorMessage;
  bool _isProcessing = false;

  Future<void> _pickImage() async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });
    widget.onError?.call(null);

    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final source = File(image.path);
      final extension = image.path.split('.').last.toLowerCase();
      const supportedExtensions = {'jpg', 'jpeg', 'png', 'webp'};
      if (!supportedExtensions.contains(extension)) {
        throw 'Formato no admitido. Usa JPG, PNG o WEBP.';
      }

      final sourceSize = await source.length();
      if (sourceSize == 0) {
        throw 'La fotografía seleccionada está vacía.';
      }
      if (sourceSize > widget.maxBytes) {
        throw 'La fotografía supera el tamaño máximo permitido de 10 MB.';
      }

      final temporaryDirectory = await getTemporaryDirectory();
      final outputPath =
          '${temporaryDirectory.path}/yanapay_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final compressed = await FlutterImageCompress.compressAndGetFile(
        source.path,
        outputPath,
        minWidth: 1920,
        minHeight: 1920,
        quality: widget.quality,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (compressed == null) {
        throw 'No se pudo optimizar la fotografía.';
      }

      final compressedFile = File(compressed.path);
      final compressedSize = await compressedFile.length();
      if (compressedSize == 0) {
        throw 'La fotografía optimizada está vacía.';
      }
      if (compressedSize > widget.maxBytes) {
        throw 'La fotografía sigue superando el tamaño máximo permitido.';
      }

      if (!mounted) return;
      setState(() => _selectedFile = compressedFile);
      widget.onChanged(compressedFile);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString();
      setState(() {
        _selectedFile = null;
        _errorMessage = message;
      });
      widget.onChanged(null);
      widget.onError?.call(message);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_selectedFile != null)
          ClipRRect(
            borderRadius: AppDimensions.borderRadiusMedium,
            child: Image.file(_selectedFile!, height: 180, fit: BoxFit.cover),
          )
        else
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.lightCream,
              borderRadius: AppDimensions.borderRadiusMedium,
              border: Border.all(color: AppColors.sand),
            ),
            child: const Icon(
              Icons.image_outlined,
              size: 52,
              color: AppColors.warmGray,
            ),
          ),
        const SizedBox(height: 10),
        if (_selectedFile != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _isProcessing
                  ? null
                  : () {
                      setState(() {
                        _selectedFile = null;
                        _errorMessage = null;
                      });
                      widget.onChanged(null);
                      widget.onError?.call(null);
                    },
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Eliminar fotografía'),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _isProcessing ? null : _pickImage,
          icon: _isProcessing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.photo_library_outlined),
          label: Text(
            _isProcessing ? 'Optimizando fotografía...' : 'Elegir fotografía',
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 6),
          Text(
            _errorMessage!,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 13,
              fontStyle: FontStyle.normal,
            ),
          ),
        ],
      ],
    );
  }
}
