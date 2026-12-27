import 'package:flutter/material.dart' hide Text;
import '../../core/l10n.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_icon.dart';
import '../../core/app_icons.dart';
import '../../core/location_service.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../prayer/location_sheet.dart';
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
  final _radii = const [1000, 2000, 5000, 10000];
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

  static double _zoomFor(int r) => switch (r) {
    1000 => 15.0,
    2000 => 14.0,
    5000 => 12.7,
    _ => 11.7,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loc = context.watch<AppSettings>().location;
    final key = '${loc.lat},${loc.lon},$_radius';
    if (_loadedFor != key) {
      _loadedFor = key;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final loc = context.read<AppSettings>().location;
    setState(() {
      _loading = true;
      _error = null;
      _selected = null;
    });
    try {
      final list = await _service.nearby(loc.lat, loc.lon, _radius);
      if (!mounted) return;
      setState(() => _items = list);
      try {
        _map.move(LatLng(loc.lat, loc.lon), _zoomFor(_radius));
      } catch (_) {
        /* map not laid out yet */
      }
    } on MasjidException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final r = await detectLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    if (r.location != null) {
      context.read<AppSettings>().setLocation(r.location!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Could not get location')),
      );
    }
  }

  void _select(Masjid m) {
    setState(() => _selected = m);
    _map.move(
      LatLng(m.lat, m.lon),
      _map.camera.zoom < 15 ? 15 : _map.camera.zoom,
    );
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
    final p = context.pal;
    final s = context.watch<AppSettings>();
    final loc = s.location;
    final center = LatLng(loc.lat, loc.lon);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageTitle(
          'Masjid',
          arabic: 'مسجد',
          trailing: TextButton.icon(
            onPressed: _locating ? null : _useMyLocation,
            icon: _locating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : AppIcon(AppIcons.myLocation, size: 18, color: p.accent),
            label: Text(
              'Near me',
              style: TextStyle(color: p.accent, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => showLocationSheet(context),
                  child: Text(
                    loc.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
                ),
              ),
              for (final r in _radii)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: Text('${r ~/ 1000} km'),
                    selected: _radius == r,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) {
                      setState(() => _radius = r);
                    },
                  ),
                ),
            ],
          ),
        ),
        // ── Map
        SizedBox(
          height: 300,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: _zoomFor(_radius),
                  minZoom: 3,
                  maxZoom: 18,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onTap: (_, __) => setState(() => _selected = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate: p.dark
                        ? '$_tileBase/dark_all/{z}/{x}/{y}.png?key=$_tileKey'
                        : '$_tileBase/voyager/{z}/{x}/{y}.png?key=$_tileKey',
                    userAgentPackageName: 'com.example.testing_project',
                    retinaMode: RetinaMode.isHighDensity(context),
                    maxNativeZoom: 19,
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: center,
                        radius: _radius.toDouble(),
                        useRadiusInMeter: true,
                        color: p.accent.withValues(alpha: 0.06),
                        borderColor: p.accent.withValues(alpha: 0.4),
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
                          color: p.surface,
                          border: Border.all(color: p.accent, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '${markers.length}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: p.accent,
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
                  RichAttributionWidget(
                    alignment: AttributionAlignment.bottomLeft,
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
                        onTap: () => launchUrl(
                          Uri.parse('https://carto.com/attributions'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (_loading)
                Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Finding masajid…',
                            style: TextStyle(fontSize: 13, color: p.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(height: 1, color: p.line),
        // ── Selected card or count
        if (_selected != null)
          _SelectedCard(
            m: _selected!,
            onDirections: () => _directions(_selected!),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: Text(
              _error != null
                  ? ''
                  : (_loading
                        ? 'SEARCHING'
                        : '${_items.length} MASAJID WITHIN ${_radius ~/ 1000} KM'),
              style: TextStyle(
                fontSize: 11.5,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
                color: p.muted,
              ),
            ),
          ),
        // ── List
        Expanded(child: _buildList(p)),
      ],
    );
  }

  Widget _buildList(Pal p) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted, height: 1.4),
              ),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _load, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }
    if (!_loading && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No masjid found here. Try a larger distance.',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted),
          ),
        ),
      );
    }
    final list = _items.take(60).toList();
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final m = list[i];
        final sel = _selected?.id == m.id;
        return Row1(
          onTap: () => _select(m),
          leading: AppIcon(
            AppIcons.mosque,
            size: 24,
            color: sel ? p.accent : p.muted,
          ),
          title: Text(
            m.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: p.ink,
            ),
          ),
          subtitle: m.address.isEmpty
              ? null
              : Text(
                  m.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
          trailing: Text(
            m.distanceLabel,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: sel ? p.accent : p.ink,
            ),
          ),
        );
      },
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.m, required this.onDirections});
  final Masjid m;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 16, 14),
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: p.dark ? 0.12 : 0.07),
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    m.distanceLabel,
                    if (m.address.isNotEmpty) m.address,
                  ].join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onDirections,
            icon: AppIcon(
              AppIcons.directions,
              size: 18,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            label: const Text('Directions'),
          ),
        ],
      ),
    );
  }
}

/// Mosque marker on the map.
class _Pin extends StatelessWidget {
  const _Pin({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? p.gold : p.accent,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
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
        boxShadow: const [
          BoxShadow(color: Color(0x552F6BFF), blurRadius: 8, spreadRadius: 2),
        ],
      ),
    );
  }
}
