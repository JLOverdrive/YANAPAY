import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';

class UserDataScreen extends StatelessWidget {
  final UserModel user;

  const UserDataScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Mis datos')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _dataCard('Nombre', user.name),
          _dataCard('Correo electrónico', user.email),
          _dataCard('Perfil', user.roleDisplayName),
          _dataCard('Estado de cuenta', user.status),
          const SizedBox(height: 12),
          const Text(
            'El rol, UID y credenciales se administran mediante los flujos seguros de autenticación y no pueden editarse desde esta pantalla.',
            style: TextStyle(color: AppColors.softCoffee),
          ),
        ],
      ),
    );
  }

  Widget _dataCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.softCoffee,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            value.isEmpty ? 'Sin información disponible' : value,
            style: const TextStyle(fontSize: 16, color: AppColors.darkCoffee),
          ),
        ),
      ),
    );
  }
}
