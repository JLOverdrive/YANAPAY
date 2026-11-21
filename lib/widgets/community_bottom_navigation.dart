import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../theme/app_theme.dart';

/// Barra inferior compartida por Inicio comunitario y Mi perfil.
class CommunityBottomNavigation extends StatelessWidget {
  final UserModel user;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const CommunityBottomNavigation({
    super.key,
    required this.user,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final canPublish = user.isMerchant || user.isDonor;
    final items = <_CommunityNavItem>[
      const _CommunityNavItem('Inicio', Icons.home_rounded),
      if (canPublish)
        const _CommunityNavItem('Publicar', Icons.add_rounded, prominent: true),
      const _CommunityNavItem('Mapa', Icons.map_outlined),
      const _CommunityNavItem('Perfil', Icons.person_outline_rounded),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
        decoration: const BoxDecoration(
          color: AppColors.lightCream,
          border: Border(top: BorderSide(color: AppColors.sand)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final selected = index == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () => onSelected(index),
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(item.prominent ? 9 : 6),
                      decoration: BoxDecoration(
                        color: item.prominent
                            ? AppColors.corn
                            : selected
                                ? AppColors.deepGreen
                                : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.icon,
                        size: item.prominent ? 25 : 23,
                        color: item.prominent || selected
                            ? item.prominent
                                ? AppColors.darkCoffee
                                : AppColors.lightCream
                            : AppColors.darkCoffee,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        fontStyle: FontStyle.normal,
                        color: selected
                            ? AppColors.deepGreen
                            : AppColors.darkCoffee,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _CommunityNavItem {
  final String label;
  final IconData icon;
  final bool prominent;

  const _CommunityNavItem(this.label, this.icon, {this.prominent = false});
}
