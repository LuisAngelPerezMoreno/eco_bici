import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/presentation/util/responsive.dart';
import 'package:flutter/material.dart';

class StationCard extends StatelessWidget {
  final StationEntity station;
  final int index;
  final VoidCallback? onTap;

  const StationCard({
    super.key,
    required this.station,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive.of(context);
    final isAvailable = station.hasAvailableBikes;
    final statusColor =
        isAvailable ? const Color(0xFF05A64B) : const Color(0xFFD64545);

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 260 + (index % 6) * 35),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(responsive.dp(1.2)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(responsive.dp(1.2)),
          child: Container(
            margin: EdgeInsets.only(bottom: responsive.hp(1.3)),
            padding: EdgeInsets.all(responsive.dp(1.45)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(responsive.dp(1.2)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 14,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.directions_bike,
                  color: statusColor,
                  size: responsive.dp(3),
                ),
                SizedBox(width: responsive.wp(3.2)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: responsive.dp(1.95),
                          color: const Color(0xFF18304A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: responsive.hp(0.8)),
                      Text(
                        'Bicicletas disponibles: ${station.freeBikes}',
                        style: TextStyle(
                          fontSize: responsive.dp(1.7),
                          color: const Color(0xFF465768),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
