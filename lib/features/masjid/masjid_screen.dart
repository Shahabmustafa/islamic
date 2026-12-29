import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/auth/account.dart';
import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../account/login_screen.dart';
import '../prayer/location_sheet.dart';
import 'distance_selector.dart';
import 'masjid_service.dart';

class MasjidScreen extends StatefulWidget {
  const MasjidScreen({super.key, this.service});
  final MasjidService? service;

  @override
  State<MasjidScreen> createState() => _MasjidScreenState();
}

class _MasjidScreenState extends State<MasjidScreen> {
  late final MasjidService _service = widget.service ?? MasjidService();
  final _map = MapController();
  final _sheet = DraggableScrollableController();

  /// Belongs to the sheet, which creates it.
  ScrollController? _list;

  /// Share of the space below the header that the list takes at rest.
  double _restSize = 0.5;
  final _radii = const [1000, 2000, 5000, 10000, 20000, 30000];
  int _radius = 2000;
  List<Masjid> _items = const [];
  Masjid? _selected;
  bool _loading = false;
  bool _locating = false;
  String? _error;
  String? _loadedFor;

  // CARTO basemap tiles (raster). Free tier: 5M requests / month.
  static const _tileBase = 'https://basemaps.cartocdn.com/rastertiles';
  static const _tileKey = 'cb1_5vrp_1_1fa35f5bc6696a958f8264ce';

  bool _mapReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.watch<AppSettings>();
    // The location is not sent to the search before the user may search.
    if (context.watch<Account>().unlocked) _refresh();
  }

  @override
  void dispose() {
    _map.dispose();
    _sheet.dispose();
    super.dispose();
  }

  void _setRadius(int r) {
    setState(() => _radius = r);
    _refresh();
  }

  /// Reloads and re-centres when the location or the radius has changed.
  void _refresh() {
    final loc = context.read<AppSettings>().location;
    final key = '${loc.lat},${loc.lon},$_radius';
    if (_loadedFor == key) return;
    _loadedFor = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fitMap();
      _load();
    });
  }

  /// Fits the whole search circle around the user.
  CameraFit _cameraFit() {
    final loc = context.read<AppSettings>().location;
    final user = LatLng(loc.lat, loc.lon);
    const d = Distance();
    return CameraFit.bounds(
      bounds: LatLngBounds.fromPoints([
        for (final bearing in [0.0, 90.0, 180.0, -90.0])
          d.offset(user, _radius, bearing),
      ]),
      // The rounded top of the list covers the lower edge of the map.
      padding: const EdgeInsets.all(
        Gap.md,
      ).copyWith(bottom: Gap.md + Corner.sheet),
    );
  }

  /// Safe at any time: before the map is laid out, [MapOptions.onMapReady]
  /// does the fitting instead.
  void _fitMap() {
    if (_mapReady) _map.fitCamera(_cameraFit());
  }

  void _listToTop() {
    final list = _list;
    if (list != null && list.hasClients) list.jumpTo(0);
  }

  /// Slides the list back down, so that the map shows again.
  void _showMap() {
    _listToTop();
    if (!_sheet.isAttached || _sheet.size <= _restSize) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _sheet.jumpTo(_restSize);
    } else {
      _sheet.animateTo(
        _restSize,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    _listToTop();
    final loc = context.read<AppSettings>().location;
    final request = _loadedFor;
    setState(() {
      _loading = true;
      _error = null;
      _selected = null;
      _items = const [];
    });
    List<Masjid> items = const [];
    String? error;
    try {
      items = await _service.nearby(loc.lat, loc.lon, _radius);
    } on MasjidException catch (e) {
      error = e.message;
    }
    // A slow answer for an earlier place or radius must not replace this one.
    if (!mounted || request != _loadedFor) return;
    setState(() {
      _items = items;
      _error = error;
      _loading = false;
    });
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final r = await detectLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    if (r.location != null) {
      _fitMap();
      await saveGpsLocation(context.read<AppSettings>(), r.location!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(r.error ?? 'Could not get location'),
          action: r.openSettings == null
              ? null
              : SnackBarAction(
                  label: context.tr('Open settings'),
                  onPressed: r.openSettings!,
                ),
        ),
      );
    }
  }

  void _select(Masjid m) {
    setState(() => _selected = m);
    _showMap();
    if (_mapReady) {
      _map.move(
        LatLng(m.lat, m.lon),
        _map.camera.zoom < 15 ? 15 : _map.camera.zoom,
      );
    }
  }

  /// Opens a map note at this place, which the OpenStreetMap community adds.
  Future<void> _reportMissing() async {
    final loc = context.read<AppSettings>().location;
    final ok = await launchUrl(
      Uri.parse(
        'https://www.openstreetmap.org/note/new#map=17/${loc.lat}/${loc.lon}',
      ),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open maps')));
    }
  }

  Future<void> _directions(Masjid m) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${m.lat},${m.lon}&travelmode=walking',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open maps')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<Account>();
    if (!account.unlocked) return _loginNeeded(account);
    final loc = context.watch<AppSettings>().location;

    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(
            title: 'Masjid',
            locationName: loc.name.split(',').first,
            onLocationTap: () => showLocationSheet(context),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: DistanceSelector(
              kilometres: [for (final r in _radii) r ~/ 1000],
              selected: _radius ~/ 1000,
              onChanged: (km) => _setRadius(km * 1000),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, area) => _mapAndList(
                area.maxHeight,
                (box.maxHeight * 0.42).clamp(80.0, 300.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The map, with the list as a sheet over it. Scrolling the list up slides
  /// it over the map first; pulling it down from its top uncovers the map.
  Widget _mapAndList(double height, double mapHeight) {
    if (height <= 0) return const SizedBox.shrink();
    // The list keeps at least 40% on small screens.
    final visibleMap = math.min(mapHeight, height * 0.6);
    _restSize = 1 - visibleMap / height;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: visibleMap + Corner.sheet,
          child: ListenableBuilder(
            listenable: _sheet,
            // Screen readers must not land on a map that is covered.
            builder: (context, map) =>
                ExcludeSemantics(excluding: _covered == 1, child: map),
            child: _buildMap(),
          ),
        ),
        DraggableScrollableSheet(
          controller: _sheet,
          initialChildSize: _restSize,
          minChildSize: _restSize,
          maxChildSize: 1,
          snap: true,
          builder: (context, controller) {
            _list = controller;
            return ListenableBuilder(
              listenable: _sheet,
              builder: (context, list) => Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                clipBehavior: Clip.antiAlias,
                // Square once it meets the header, so no map shows there.
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Corner.sheet * (1 - _covered)),
                ),
                child: list,
              ),
              child: _buildList(controller),
            );
          },
        ),
      ],
    );
  }

  /// How much of the map the list covers: 0 at rest, 1 when it is hidden.
  double get _covered {
    if (!_sheet.isAttached) return 0;
    return ((_sheet.size - _restSize) / (1 - _restSize)).clamp(0.0, 1.0);
  }

  Widget _buildMap() {
    final loc = context.read<AppSettings>().location;
    final center = LatLng(loc.lat, loc.lon);
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCameraFit: _cameraFit(),
            onMapReady: () {
              _mapReady = true;
              _fitMap();
            },
            minZoom: 3,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onTap: (_, __) => setState(() => _selected = null),
          ),
          children: [
            TileLayer(
              urlTemplate: dark
                  ? '$_tileBase/dark_all/{z}/{x}/{y}.png?key=$_tileKey'
                  : '$_tileBase/voyager/{z}/{x}/{y}.png?key=$_tileKey',
              userAgentPackageName: 'com.noorvia.app',
              retinaMode: RetinaMode.isHighDensity(context),
              maxNativeZoom: 19,
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: center,
                  radius: _radius.toDouble(),
                  useRadiusInMeter: true,
                  color: scheme.primary.withValues(alpha: 0.06),
                  borderColor: scheme.primary.withValues(alpha: 0.6),
                  borderStrokeWidth: 1,
                ),
              ],
            ),
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 48,
                size: const Size(40, 40),
                disableClusteringAtZoom: 16,
                markers: [
                  for (final m in _items.take(300))
                    Marker(
                      point: LatLng(m.lat, m.lon),
                      width: _selected?.id == m.id ? 46 : 34,
                      height: _selected?.id == m.id ? 46 : 34,
                      child: GestureDetector(
                        onTap: () => _select(m),
                        child: _Pin(selected: _selected?.id == m.id),
                      ),
                    ),
                ],
                builder: (context, markers) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                    border: Border.all(color: scheme.primary, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '${markers.length}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: center,
                  width: 22,
                  height: 22,
                  child: const _YouDot(),
                ),
              ],
            ),
            Padding(
              // Clear of the list, which covers the lower edge.
              padding: const EdgeInsets.only(bottom: Corner.sheet),
              child: RichAttributionWidget(
                // Opposite corner from the "my location" button.
                alignment: Directionality.of(context) == TextDirection.rtl
                    ? AttributionAlignment.bottomRight
                    : AttributionAlignment.bottomLeft,
                showFlutterMapAttribution: false,
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                    ),
                  ),
                  TextSourceAttribution(
                    'CARTO',
                    onTap: () =>
                        launchUrl(Uri.parse('https://carto.com/attributions')),
                  ),
                ],
              ),
            ),
          ],
        ),
        PositionedDirectional(
          end: Gap.md,
          bottom: Gap.md + Corner.sheet,
          // Square and light, so it is not taken for a masjid on the map.
          child: IconButton(
            tooltip: context.tr('Use my current location'),
            style: IconButton.styleFrom(
              fixedSize: const Size.square(kTouchTarget),
              backgroundColor: scheme.surface,
              disabledBackgroundColor: scheme.surface,
              foregroundColor: scheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Corner.control),
                side: BorderSide(color: AppColors.of(context).controlBorder),
              ),
            ),
            onPressed: _locating ? null : _useMyLocation,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const AppIcon(AppIcons.navigation, size: 22),
          ),
        ),
      ],
    );
  }

  Widget _loginNeeded(Account account) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TabHeader(title: 'Masjid'),
        Expanded(
          child: StateMessage(
            icon: AppIcons.mosque,
            title: LoginFeature.masjid.reason,
            message: 'See masajid on the map, with distance and directions.',
            primaryLabel: 'Log in',
            onPrimary: () => requireLogin(context, LoginFeature.masjid),
            secondaryLabel: account.canSkip ? 'Not now' : null,
            onSecondary: account.canSkip ? account.skip : null,
          ),
        ),
      ],
    );
  }

  /// Every state scrolls with the sheet, so the map can always be uncovered.
  Widget _buildList(ScrollController controller) {
    final state = _buildState();
    final km = _radius ~/ 1000;
    // The selected masjid moves to the top instead of being shown twice.
    final list = [
      ?_selected,
      for (final m in _items)
        if (m.id != _selected?.id) m,
    ];
    // The list changes size while it slides over the map. For the tab bar only
    // the slide itself counts.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) => true,
      child: CustomScrollView(
        controller: controller,
        slivers: [
          PinnedHeaderSliver(
            child: _ListHeader(
              title: state == null
                  ? '${_items.length} masajid within $km km'
                  : null,
            ),
          ),
          if (state != null)
            SliverFillRemaining(hasScrollBody: false, child: state)
          else ...[
            SliverList.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final m = list[i];
                return Column(
                  key: ValueKey(m.id),
                  children: [
                    _MasjidRow(
                      masjid: m,
                      selected: m.id == _selected?.id,
                      onTap: () => _select(m),
                      onDirections: () => _directions(m),
                    ),
                    const Divider(indent: Gap.page, endIndent: Gap.page),
                  ],
                );
              },
            ),
            SliverToBoxAdapter(child: _buildMissing()),
          ],
        ],
      ),
    );
  }

  /// Error, loading or empty; null when there are masajid to list.
  Widget? _buildState() {
    if (_error != null) {
      return StateMessage(
        icon: AppIcons.map,
        title: 'Could not load masajid',
        message: _error!,
        primaryLabel: 'Try again',
        onPrimary: _load,
      );
    }
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: Gap.md),
            Text(
              'Finding masajid…',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }
    if (_items.isNotEmpty) return null;
    final wider = _radius < _radii.last;
    return StateMessage(
      icon: AppIcons.mosque,
      title: 'No masjid found within ${_radius ~/ 1000} km',
      message: 'Some masajid are not on the map yet.',
      primaryLabel: wider ? 'Show within ${_radii.last ~/ 1000} km' : null,
      onPrimary: wider ? () => _setRadius(_radii.last) : null,
      secondaryLabel: 'Add a missing masjid',
      onSecondary: _reportMissing,
    );
  }

  Widget _buildMissing() => Padding(
    padding: EdgeInsets.fromLTRB(
      Gap.page,
      Gap.page,
      Gap.page,
      Gap.page + Gap.lg + bottomInset(context),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Some masajid are not on the map yet.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: Gap.sm),
        OutlinedButton(
          onPressed: _reportMissing,
          child: const Text('Add a missing masjid'),
        ),
      ],
    ),
  );
}

/// Stays at the top of the list: the handle that shows it can be pulled, and
/// how many masajid there are.
class _ListHeader extends StatelessWidget {
  const _ListHeader({this.title});
  final String? title;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.sm),
          child: Center(
            child: Container(
              width: Gap.xl + Gap.sm,
              height: Gap.xs,
              decoration: BoxDecoration(
                color: AppColors.of(context).controlBorder,
                borderRadius: BorderRadius.circular(Gap.xs / 2),
              ),
            ),
          ),
        ),
        if (title case final title?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Gap.page,
              Gap.xs,
              Gap.page,
              Gap.sm,
            ),
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
      ],
    ),
  );
}

class _MasjidRow extends StatelessWidget {
  const _MasjidRow({
    required this.masjid,
    required this.selected,
    required this.onTap,
    required this.onDirections,
  });
  final Masjid masjid;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) => AppRow(
    horizontalPadding: Gap.page,
    title: masjid.displayName,
    subtitle: [
      context.tr(masjid.distanceLabel),
      // Isolated, so an English address reads correctly in Urdu.
      if (masjid.address.isNotEmpty) '\u2068${masjid.address}\u2069',
    ].join(', '),
    selected: selected,
    onTap: onTap,
    trailing: SmallButton(
      icon: AppIcons.directions,
      label: 'Directions',
      onPressed: onDirections,
    ),
  );
}

/// Mosque marker on the map.
class _Pin extends StatelessWidget {
  const _Pin({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.light.gold : AppColors.light.brandCard,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Center(
        child: AppIcon(
          AppIcons.mosqueDome,
          size: selected ? 24 : 18,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// The blue "you are here" dot.
class _YouDot extends StatelessWidget {
  const _YouDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF2F6BFF),
        border: Border.all(color: Colors.white, width: 3),
      ),
    );
  }
}
