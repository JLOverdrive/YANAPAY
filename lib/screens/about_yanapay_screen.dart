import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AboutYanapayScreen extends StatelessWidget {
  const AboutYanapayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Acerca de YANAPAY')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Image.asset(
            'assets/images/yanapay_logo_claro.png',
            height: 92,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          const Text(
            'YANAPAY',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.deepGreen,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Nuestro propósito',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'YANAPAY es una aplicación orientada a fortalecer la solidaridad comunitaria y facilitar el acceso a alimentos mediante la conexión entre comerciantes, personas solidarias y personas interesadas.\n\nA través de promociones, donaciones y víveres prepagados, busca promover el aprovechamiento de alimentos y la colaboración dentro de la comunidad.',
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Participación comunitaria',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Comerciantes publican alimentos y promociones.\nPersonas solidarias registran donaciones y víveres prepagados.\nPersonas interesadas consultan las opciones disponibles.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'La historia y futuras colaboraciones de YANAPAY se incorporarán cuando exista información oficial para compartir.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.softCoffee),
          ),
        ],
      ),
    );
  }
}
