import 'package:eco_bici/src/presentation/stations/list_stations_ui.dart';
import 'package:flutter/material.dart';
import 'package:eco_bici/globals.dart' as globals;
import 'package:eco_bici/src/presentation/util/responsive.dart';

class HomeUI extends StatefulWidget {
  static const String id = "home_ui";
  final VoidCallback? onShowStations;

  const HomeUI({super.key, this.onShowStations});

  @override
  State<HomeUI> createState() => _HomeUIState();
}

class _HomeUIState extends State<HomeUI> {
  @override
  Widget build(BuildContext context) {
    globals.responsive = Responsive.of(context);
    final responsive = globals.responsive!;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: responsive.wp(9)),
          child: Column(
            children: [
              SizedBox(height: responsive.hp(4.2)),
              SizedBox(
                key: const Key('home.logo'),
                height: responsive.hp(20),
                child: Image.asset(
                  'assets/images/logos/logo_ecobici.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              Expanded(
                child: SizedBox(
                  key: const Key('home.bikeImage'),
                  width: responsive.wp(84),
                  child: Image.asset(
                    'assets/images/home/bici_ecobici.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: responsive.hp(7.4),
                child: ElevatedButton.icon(
                  key: const Key('home.showStationsButton'),
                  onPressed:
                      widget.onShowStations ??
                      () {
                        Navigator.of(
                          context,
                          rootNavigator: true,
                        ).pushNamed(ListStationsUI.id);
                      },
                  icon: Icon(
                    Icons.location_city_rounded,
                    size: responsive.dp(2.2),
                  ),
                  label: Text(
                    'Mostrar estaciones',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: responsive.dp(2.05),
                      letterSpacing: 0.1,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFF05A64B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(responsive.dp(1.1)),
                    ),
                  ),
                ),
              ),
              SizedBox(height: responsive.hp(5.5)),
            ],
          ),
        ),
      ),
    );
  }
}
