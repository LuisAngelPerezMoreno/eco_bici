import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/presentation/util/responsive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class StationDetailUI extends StatefulWidget {
  final StationEntity station;

  static const String id = "station_detail_ui";
  const StationDetailUI({super.key, required this.station});

  @override
  State<StationDetailUI> createState() => _StationDetailUIState();
}

class _StationDetailUIState extends State<StationDetailUI> {
  static const _backgroundColor = Color(0xFFF2F2F2);
  static const _primaryGreen = Color(0xFF05A64B);
  static const _primaryText = Color(0xFF18304A);
  static const _mutedText = Color(0xFF708090);

  Future<void> _openDirections() async {
    final destination = LatLng(
      widget.station.latitude,
      widget.station.longitude,
    );
    final label = Uri.encodeComponent(widget.station.name);

    final Uri uri;
    if (kIsWeb) {
      uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}',
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      uri = Uri.parse(
        'http://maps.apple.com/?daddr=${destination.latitude},${destination.longitude}&q=$label',
      );
    } else {
      uri = Uri.parse(
        'geo:${destination.latitude},${destination.longitude}?q=${destination.latitude},${destination.longitude}($label)',
      );
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la app de mapas en este dispositivo.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);
    final stationPoint = LatLng(
      widget.station.latitude,
      widget.station.longitude,
    );
    final totalCapacity = widget.station.freeBikes + widget.station.emptySlots;
    final bool hasAvailableBikes = widget.station.hasAvailableBikes;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: _backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: Text(
          widget.station.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _primaryText,
            fontWeight: FontWeight.w700,
            fontSize: responsive.dp(2.6),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: responsive.hp(7.2),
            child: FilledButton.icon(
              onPressed: _openDirections,
              style: FilledButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.dp(1.2)),
                ),
              ),
              icon: const Icon(Icons.navigation_outlined),
              label: Text(
                'Cómo llegar',
                style: TextStyle(
                  fontSize: responsive.dp(1.9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/images/stations/station_ecobici.jpeg",
                width: double.infinity,
                height: responsive.hp(25),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: responsive.hp(2)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(responsive.dp(1.6)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(responsive.dp(1.3)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 14,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: responsive.dp(4.3),
                        height: responsive.dp(4.3),
                        decoration: BoxDecoration(
                          color:
                              hasAvailableBikes
                                  ? _primaryGreen.withValues(alpha: 0.12)
                                  : const Color(
                                    0xFFD64545,
                                  ).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          hasAvailableBikes
                              ? Icons.pedal_bike_rounded
                              : Icons.remove_circle_outline_rounded,
                          color:
                              hasAvailableBikes
                                  ? _primaryGreen
                                  : const Color(0xFFD64545),
                          size: responsive.dp(2.4),
                        ),
                      ),
                      SizedBox(width: responsive.wp(3)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Resumen de disponibilidad',
                              style: TextStyle(
                                color: _primaryText,
                                fontSize: responsive.dp(1.9),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: responsive.hp(0.35)),
                            Text(
                              hasAvailableBikes
                                  ? 'Hay bicicletas listas para tomar.'
                                  : 'Sin bicicletas disponibles en este momento.',
                              style: TextStyle(
                                color: _mutedText,
                                fontSize: responsive.dp(1.55),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.hp(1.8)),
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Bicicletas',
                          value: widget.station.freeBikes.toString(),
                          valueColor: _primaryGreen,
                        ),
                      ),
                      SizedBox(width: responsive.wp(3)),
                      Expanded(
                        child: _StatTile(
                          label: 'Espacios vacíos',
                          value: widget.station.emptySlots.toString(),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.hp(1.2)),
                  _InfoRow(
                    icon: Icons.dataset_outlined,
                    label: 'Capacidad total',
                    value: totalCapacity.toString(),
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.hp(2)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(responsive.dp(1.2)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(responsive.dp(1.3)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 14,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(responsive.dp(1.1)),
                    child: SizedBox(
                      height: responsive.hp(15),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: stationPoint,
                          initialZoom: 16,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.eco_bici.app',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: stationPoint,
                                width: 42,
                                height: 42,
                                child: const Icon(
                                  Icons.location_on,
                                  color: _primaryGreen,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: responsive.hp(1.1)),
                  _InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Coordenadas',
                    value:
                        '${widget.station.latitude.toStringAsFixed(5)}, ${widget.station.longitude.toStringAsFixed(5)}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatTile({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF18304A),
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.wp(3.8),
        vertical: responsive.hp(1.35),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FA),
        borderRadius: BorderRadius.circular(responsive.dp(1.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF708090),
              fontSize: responsive.dp(1.45),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: responsive.hp(0.45)),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: responsive.dp(2.5),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);

    return Row(
      children: [
        Icon(icon, color: const Color(0xFF05A64B), size: responsive.dp(2.2)),
        SizedBox(width: responsive.wp(2.6)),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: responsive.dp(1.6),
                color: const Color(0xFF465768),
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: Color(0xFF18304A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
