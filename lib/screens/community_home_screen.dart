import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/publication_model.dart';
import '../models/user_model.dart';
import '../services/publication_repository.dart';
import '../services/external_navigation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/community_bottom_navigation.dart';
import 'profile_screen.dart';
import 'publication_menu_screen.dart';
import 'community_map_screen.dart';
import 'publication_detail_screen.dart';
import 'publication_category_screen.dart';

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
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedKind;
  bool _sortNewestFirst = true;
  final List<PublicationModel> _feedItems = [];
  Object? _feedError;
  bool _isLoadingFeed = false;
  bool _hasMoreFeed = true;
  dynamic _lastFeedDocument;

  bool get _canPublish => widget.user.isMerchant || widget.user.isDonor;

  String get _publishLabel =>
      widget.user.isDonor ? 'Publicar donación' : 'Publicar producto';

  @override
  void initState() {
    super.initState();
    _loadNextFeedPage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 420) {
              _loadNextFeedPage();
            }
            return false;
          },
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
        _roundIconButton(Icons.tune_rounded),
      ],
    );
  }

  Widget _roundIconButton(IconData icon) {
    return Material(
      color: AppColors.lightCream,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _showFilters,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(11),
              child: Icon(icon, size: 21, color: AppColors.darkCoffee),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.sand.withValues(alpha: .6)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _searchQuery = value);
          if (value.trim().isNotEmpty) _loadAllMatchingPages();
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Buscar alimentos, productos o negocios...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.darkCoffee,
            size: 23,
          ),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpiar búsqueda',
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  icon: const Icon(Icons.close_rounded),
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
                        onPressed: () => _openCategory('Promociones'),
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
                onTap: () => _openCategory(item.label),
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

  void _openCategory(String label) {
    if (label == 'Mapa') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CommunityMapScreen(user: widget.user),
        ),
      );
      return;
    }
    final kind = label == 'Promociones'
        ? PublicationModel.kindDiscount
        : label == 'Donaciones'
        ? PublicationModel.kindDirectDonation
        : PublicationModel.kindPrepaidSupplies;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PublicationCategoryScreen(
          user: widget.user,
          title: label.replaceAll('\n', ' '),
          kind: kind,
        ),
      ),
    );
  }

  void _openAllPublications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PublicationCategoryScreen(
          user: widget.user,
          title: 'Todas las publicaciones',
        ),
      ),
    );
  }

  Future<void> _showFilters() async {
    var selectedKind = _selectedKind;
    var sortNewestFirst = _sortNewestFirst;
    final applied = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Filtrar publicaciones',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkCoffee,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tipo de publicación',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                  ),
                ),
                _filterRadio(
                  context,
                  label: 'Todas',
                  value: null,
                  selectedValue: selectedKind,
                  onChanged: (value) =>
                      setSheetState(() => selectedKind = value),
                ),
                _filterRadio(
                  context,
                  label: 'Promociones',
                  value: PublicationModel.kindDiscount,
                  selectedValue: selectedKind,
                  onChanged: (value) =>
                      setSheetState(() => selectedKind = value),
                ),
                _filterRadio(
                  context,
                  label: 'Donaciones',
                  value: PublicationModel.kindDirectDonation,
                  selectedValue: selectedKind,
                  onChanged: (value) =>
                      setSheetState(() => selectedKind = value),
                ),
                _filterRadio(
                  context,
                  label: 'Víveres prepagados',
                  value: PublicationModel.kindPrepaidSupplies,
                  selectedValue: selectedKind,
                  onChanged: (value) =>
                      setSheetState(() => selectedKind = value),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Orden',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepGreen,
                  ),
                ),
                _filterRadio(
                  context,
                  label: 'Más recientes',
                  value: 'newest',
                  selectedValue: sortNewestFirst ? 'newest' : 'oldest',
                  onChanged: (_) => setSheetState(() => sortNewestFirst = true),
                ),
                _filterRadio(
                  context,
                  label: 'Más antiguas',
                  value: 'oldest',
                  selectedValue: sortNewestFirst ? 'newest' : 'oldest',
                  onChanged: (_) =>
                      setSheetState(() => sortNewestFirst = false),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setSheetState(() {
                            selectedKind = null;
                            sortNewestFirst = true;
                          });
                        },
                        child: const Text('Limpiar filtros'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Aplicar filtros'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (applied == true && mounted) {
      setState(() {
        _selectedKind = selectedKind;
        _sortNewestFirst = sortNewestFirst;
      });
      _resetFeed().then((_) {
        if (mounted && _selectedKind != null) _loadAllMatchingPages();
      });
    }
  }

  Widget _filterRadio(
    BuildContext context, {
    required String label,
    required String? value,
    required String? selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return RadioListTile<String?>(
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: AppColors.deepGreen,
      title: Text(label),
      value: value,
      groupValue: selectedValue,
      onChanged: onChanged,
    );
  }

  Future<void> _resetFeed() async {
    if (!mounted) return;
    setState(() {
      _feedItems.clear();
      _feedError = null;
      _lastFeedDocument = null;
      _hasMoreFeed = true;
    });
    await _loadNextFeedPage();
  }

  Future<void> _loadAllMatchingPages() async {
    while (mounted && _hasMoreFeed && !_isLoadingFeed) {
      await _loadNextFeedPage();
    }
  }

  Future<void> _loadNextFeedPage() async {
    if (!mounted || _isLoadingFeed || !_hasMoreFeed) return;
    setState(() => _isLoadingFeed = true);
    try {
      final page = await _publicationRepository.getAvailableCommunityPage(
        startAfter: _lastFeedDocument,
        pageSize: 12,
        kind: _selectedKind,
        newestFirst: _sortNewestFirst,
      );
      if (!mounted) return;
      final knownIds = _feedItems.map((item) => item.id).toSet();
      setState(() {
        _feedItems.addAll(page.items.where((item) => knownIds.add(item.id)));
        _lastFeedDocument = page.lastDocument;
        _hasMoreFeed = page.hasMore && page.lastDocument != null;
        _feedError = null;
      });
    } catch (error) {
      debugPrint('[YANAPAY FEED] Error al consultar publicaciones: $error');
      if (mounted) setState(() => _feedError = error);
    } finally {
      if (mounted) setState(() => _isLoadingFeed = false);
    }
  }

  Widget _buildNearbySection() {
    final visible = _filteredPublications(_feedItems);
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
            if (_hasMoreFeed)
              const Text(
                'Desliza para ver más',
                style: TextStyle(fontSize: 12, color: AppColors.deepGreen),
              ),
          ],
        ),
        if (_feedError != null && _feedItems.isEmpty)
          _feedMessage(
            'No se pudieron consultar las publicaciones.',
            onRetry: _resetFeed,
          )
        else if (visible.isEmpty && !_isLoadingFeed)
          _feedMessage(
            _searchQuery.trim().isEmpty
                ? 'Todavía no hay víveres disponibles en la comunidad.'
                : 'No encontramos publicaciones para tu búsqueda.',
          )
        else ...[
          _buildPublicationRows(visible),
          if (_isLoadingFeed)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_feedError != null)
            _feedMessage('No se pudo cargar la siguiente página.'),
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
  }

  Widget _buildPublicationRows(List<PublicationModel> items) {
    final rows = <Widget>[];
    for (var index = 0; index < items.length; index += 2) {
      final first = items[index];
      final second = index + 1 < items.length ? items[index + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPublicationCard(first)),
              const SizedBox(width: 10),
              Expanded(
                child: second == null
                    ? const SizedBox.shrink()
                    : _buildPublicationCard(second),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  List<PublicationModel> _filteredPublications(
    List<PublicationModel> publications,
  ) {
    final query = _normalize(_searchQuery);
    final filtered = publications.where((item) {
      final matchesKind = _selectedKind == null || item.kind == _selectedKind;
      if (!matchesKind) return false;
      if (query.isEmpty) return true;
      final searchable = _normalize(
        [
          item.title,
          item.products,
          item.description,
          item.merchantName,
          item.locationLabel ?? '',
        ].join(' '),
      );
      return searchable.contains(query);
    }).toList();
    filtered.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt;
      final bDate = b.updatedAt ?? b.createdAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      final comparison = bDate.compareTo(aDate);
      return _sortNewestFirst ? comparison : -comparison;
    });
    return filtered;
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .trim();
  }

  Widget _feedMessage(String message, {VoidCallback? onRetry}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: const TextStyle(color: AppColors.softCoffee)),
        if (onRetry != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reintentar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.deepGreen,
              side: BorderSide(
                color: AppColors.deepGreen.withValues(alpha: .55),
              ),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ],
    ),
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
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                PublicationDetailScreen(publication: item, user: widget.user),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: item.secureUrl != null
                  ? Image.network(
                      item.secureUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFE7F0C6),
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.deepGreen,
                            size: 32,
                          ),
                        ),
                      ),
                    )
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepGreen.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kind,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.softCoffee,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _buildCardFooter(item),
                  if (_hasValidLocation(item)) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: OutlinedButton.icon(
                        onPressed: () => _openDirections(item),
                        icon: const Icon(Icons.directions_outlined, size: 16),
                        label: const Text('Cómo llegar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepGreen,
                          side: BorderSide(
                            color: AppColors.deepGreen.withValues(alpha: .55),
                          ),
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasValidLocation(PublicationModel item) {
    final latitude = item.latitude;
    final longitude = item.longitude;
    return latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  Future<void> _openDirections(PublicationModel item) async {
    final opened = await ExternalNavigationService.openDirections(
      latitude: item.latitude!,
      longitude: item.longitude!,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay una aplicación de navegación disponible.'),
        ),
      );
    }
  }

  Widget _buildCardFooter(PublicationModel item) {
    if (item.kind == PublicationModel.kindDiscount &&
        item.discountPrice != null) {
      return Row(
        children: [
          Text(
            '\$${item.discountPrice!.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.deepGreen,
            ),
          ),
          if (item.originalPrice != null) ...[
            const SizedBox(width: 6),
            Text(
              '\$${item.originalPrice!.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.softCoffee,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ],
      );
    }
    return Text(
      'Disponible · ${item.quantityAvailable}',
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.deepGreen,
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
