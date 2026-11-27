import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Ayuda y soporte')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.help_outline_rounded,
                    size: 52,
                    color: AppColors.deepGreen,
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Ayuda y soporte',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'El servicio de ayuda y soporte de YANAPAY estará disponible próximamente. Estamos trabajando para ofrecer un canal de atención a nuestra comunidad.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
