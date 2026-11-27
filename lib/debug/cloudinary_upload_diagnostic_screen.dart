import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cloudinary_upload_result.dart';
import '../services/cloudinary_upload_service.dart';
import '../widgets/image_picker_field.dart';

/// Diagnóstico temporal de Etapa 2.
/// Solo debe abrirse desde main.dart en DEBUG mediante dart-define.
class CloudinaryUploadDiagnosticScreen extends StatefulWidget {
  const CloudinaryUploadDiagnosticScreen({super.key});

  @override
  State<CloudinaryUploadDiagnosticScreen> createState() =>
      _CloudinaryUploadDiagnosticScreenState();
}

class _CloudinaryUploadDiagnosticScreenState
    extends State<CloudinaryUploadDiagnosticScreen> {
  final _auth = FirebaseAuth.instance;
  final _uploadService = CloudinaryUploadService();

  File? _optimizedFile;
  int? _optimizedSize;
  CloudinaryUploadResult? _result;
  String? _errorMessage;
  bool _isUploading = false;

  @override
  void dispose() {
    _uploadService.dispose();
    super.dispose();
  }

  void _onImageChanged(File? file) {
    setState(() {
      _optimizedFile = file;
      _optimizedSize = null;
      _result = null;
      _errorMessage = null;
    });
    if (file != null) {
      file.length().then((size) {
        if (mounted && identical(file, _optimizedFile)) {
          setState(() => _optimizedSize = size);
        }
      });
    }
  }

  Future<void> _upload() async {
    if (_isUploading) return;
    final file = _optimizedFile;
    if (file == null) {
      setState(
        () => _errorMessage = 'Selecciona una fotografía antes de subirla.',
      );
      return;
    }
    if (_auth.currentUser == null) {
      setState(
        () => _errorMessage = 'No hay una sesión autenticada. Inicia sesión y vuelve a abrir la prueba.',
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _result = null;
      _errorMessage = null;
    });

    try {
      final result = await _uploadService.uploadImage(file);
      if (!mounted) return;
      setState(() => _result = result);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  String _formatSize(int? bytes) {
    if (bytes == null) return '—';
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final hasSession = _auth.currentUser != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnóstico Cloudinary')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Prueba temporal de Etapa 2',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                hasSession
                    ? 'Sesión Firebase detectada. La subida solo comenzará al pulsar el botón.'
                    : 'No hay una sesión Firebase activa. Inicia sesión para probar la subida.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              ImagePickerField(onChanged: _onImageChanged),
              const SizedBox(height: 10),
              Text(
                'Tamaño optimizado: ${_formatSize(_optimizedSize)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _upload,
                  child: _isUploading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Probar subida a Cloudinary'),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 18),
                _MessageCard(
                  icon: Icons.error_outline_rounded,
                  title: 'La prueba no se completó',
                  message: _errorMessage!,
                  isError: true,
                ),
              ],
              if (_result != null) ...[
                const SizedBox(height: 18),
                _MessageCard(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Subida completada',
                  message: 'Cloudinary devolvió secure_url y public_id.',
                ),
                const SizedBox(height: 10),
                SelectableText('secure_url: ${_result!.secureUrl}'),
                const SizedBox(height: 5),
                SelectableText('public_id: ${_result!.publicId}'),
              ],
              const SizedBox(height: 22),
              const Text(
                'Esta pantalla no guarda publicaciones en Firestore y debe retirarse después de la prueba.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool isError;

  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isError ? Colors.red.shade800 : Colors.green.shade800;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
