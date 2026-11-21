import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/community_bottom_navigation.dart';
import 'profile_screen.dart';
import 'publication_menu_screen.dart';
import 'notifications_screen.dart';
import 'community_map_screen.dart';

/// Pantalla 05 · Inicio comunitario compartido por los tres perfiles.
class CommunityHomeScreen extends StatefulWidget {
  final UserModel user;

  const CommunityHomeScreen({super.key, required this.user});

  @override
  State<CommunityHomeScreen> createState() => _CommunityHomeScreenState();
}

class _CommunityHomeScreenState extends State<CommunityHomeScreen> {
  int _selectedTab = 0;
  final _publicationRepository = PublicationRepository();

  bool get _canPublish => widget.user.isMerchant || widget.user.isDonor;

  String get _publishLabel =>
      widget.user.isDonor ? 'Publicar donación' : 'Publicar producto';

  void _showPending(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature estará disponible en una próxima pantalla.'),
          backgroundColor: AppColors.deepGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 34,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  const SizedBox(height: 14),
                  _buildPromotionBanner(),
                  const SizedBox(height: 9),
                  _buildCarouselDots(),
                  const SizedBox(height: 14),
                  _buildCategories(),
                  const SizedBox(height: 20),
                  _buildNearbySection(),
                  if (_canPublish) ...[
                    const SizedBox(height: 16),
                    _buildPublishAction(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CommunityBottomNavigation(
        user: widget.user,
        currentIndex: _selectedTab,
        onSelected: _onNavigationSelected,
      ),
    );
  }

  Widget _buildHeader() {
    final name = widget.user.name.trim().isEmpty
        ? 'Hola'
        : widget.user.name.trim();
    final initial = name.substring(0, 1).toUpperCase();
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.corn,
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkCoffee,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, $name 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.normal,
                  color: AppColors.darkCoffee,
                ),
              ),
              const Text(
                'Comunidad de Sisid',
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.normal,
                  color: AppColors.softCoffee,
                ),
              ),
            ],
          ),
        ),
        _roundIconButton(Icons.notifications_none_rounded, 'Notificaciones'),
        const SizedBox(width: 8),
        _roundIconButton(Icons.tune_rounded, 'Filtros'),
      ],
    );
  }

  Widget _roundIconButton(IconData icon, String feature) {
    return Material(
      color: AppColors.lightCream,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: feature == 'Notificaciones'
            ? () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NotificationsScreen(user: widget.user),
                ),
              )
            : () => _showPending(feature),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Icon(icon, size: 21, color: AppColors.darkCoffee),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Material(
      color: AppColors.lightCream,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: () => _showPending('La búsqueda'),
        borderRadius: BorderRadius.circular(28),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.sand.withValues(alpha: .6)),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: AppColors.darkCoffee, size: 23),
              SizedBox(width: 10),
              Text(
                'Buscar alimentos, promociones...',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.normal,
                  color: AppColors.softCoffee,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromotionBanner() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final proportionalHeight = constraints.maxWidth * .52;
        final bannerHeight = proportionalHeight.clamp(176.0, 200.0).toDouble();
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: bannerHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/vegetables_basket.png',
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xE61F4D3A),
                        Color(0x991F4D3A),
                        Color(0x001F4D3A),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Promociones\nlocales',
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.04,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                          color: AppColors.lightCream,
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Aprovecha ofertas\ncerca de ti.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.15,
                          fontStyle: FontStyle.normal,
                          color: AppColors.lightCream,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _showPending('Las promociones'),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.lightCream,
                          foregroundColor: AppColors.deepGreen,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Ver ofertas  →',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarouselDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [_dot(true), _dot(false), _dot(false)],
    );
  }

  Widget _dot(bool active) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 3),
    width: active ? 8 : 7,
    height: active ? 8 : 7,
    decoration: BoxDecoration(
      color: active ? AppColors.deepGreen : AppColors.sand,
      shape: BoxShape.circle,
    ),
  );

  Widget _buildCategories() {
    final categories = [
      _CategoryData('Promociones', Icons.sell_rounded, const Color(0xFFFFE8B5)),
      _CategoryData(
        'Donaciones',
        Icons.handshake_rounded,
        const Color(0xFFFFDDCE),
      ),
      _CategoryData(
        'Víveres\nprepagados',
        Icons.shopping_basket_rounded,
        const Color(0xFFE7F0C6),
      ),
      _CategoryData('Mapa', Icons.location_on_rounded, const Color(0xFFFFDFD3)),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: categories
          .map(
            (item) => Expanded(
              child: InkWell(
                onTap: () => _showPending(item.label.replaceAll('\n', ' ')),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: item.background,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.icon,
                          color: AppColors.deepGreen,
                          size: 27,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.normal,
                          color: AppColors.darkCoffee,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildNearbySection() {
    return StreamBuilder<List<PublicationModel>>(
      stream: _publicationRepository.watchAvailableCommunity(),
      builder: (context, snapshot) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Cerca de ti',
                    style: TextStyle(
                      fontFamily: AppTheme.titleFontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.normal,
                      color: AppColors.darkCoffee,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _showPending('Todas las publicaciones'),
                  child: const Text(
                    'Ver todas  →',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.normal,
                      color: AppColors.deepGreen,
                    ),
                  ),
                ),
              ],
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              _feedMessage('No se pudieron consultar las publicaciones.')
            else if (snapshot.data == null || snapshot.data!.isEmpty)
              _feedMessage(
                'Todavía no hay víveres disponibles en la comunidad.',
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: snapshot.data!
                    .take(2)
                    .map(
                      (item) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: item == snapshot.data!.first ? 5 : 0,
                            left: item == snapshot.data!.first ? 0 : 5,
                          ),
                          child: _buildPublicationCard(item),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              const Text(
                'Acércate al establecimiento para consultar si los productos siguen disponibles. La entrega está sujeta a disponibilidad y al criterio del comerciante.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.25,
                  color: AppColors.softCoffee,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _feedMessage(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Text(message, style: const TextStyle(color: AppColors.softCoffee)),
  );

  Widget _buildPublicationCard(PublicationModel item) {
    final place = item.merchantName.isEmpty
        ? 'Aporte comunitario'
        : item.merchantName;
    final kind = item.kind == PublicationModel.kindDiscount
        ? 'Descuento'
        : item.kind == PublicationModel.kindDirectDonation
        ? 'Donación directa'
        : 'Víveres prepagados';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.sand.withValues(alpha: .6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 88,
            width: double.infinity,
            child: item.secureUrl != null
                ? Image.network(item.secureUrl!, fit: BoxFit.cover)
                : const ColoredBox(
                    color: Color(0xFFE7F0C6),
                    child: Center(
                      child: Icon(
                        Icons.shopping_basket_outlined,
                        color: AppColors.deepGreen,
                        size: 36,
                      ),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$kind · $place',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.softCoffee,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Disponible · ${item.quantityAvailable}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishAction() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PublicationMenuScreen(user: widget.user),
          ),
        ),
        icon: Icon(
          widget.user.isDonor
              ? Icons.volunteer_activism_rounded
              : Icons.storefront_rounded,
        ),
        label: Text(
          _publishLabel,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.normal,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepGreen,
          foregroundColor: AppColors.lightCream,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }

  void _onNavigationSelected(int index) {
    setState(() => _selectedTab = index);
    if (index == 0) return;
    if (index == (_canPublish ? 3 : 2)) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ProfileScreen(user: widget.user)),
      );
      return;
    }
    if (_canPublish && index == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PublicationMenuScreen(user: widget.user),
        ),
      );
      return;
    }
    if (index == (_canPublish ? 2 : 1)) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CommunityMapScreen(user: widget.user),
        ),
      );
    }
  }
}

class _CategoryData {
  final String label;
  final IconData icon;
  final Color background;

  const _CategoryData(this.label, this.icon, this.background);
}
