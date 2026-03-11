import 'dart:ui';

import 'package:eco_bici/globals.dart';
import 'package:eco_bici/init.dart';
import 'package:eco_bici/src/presentation/home/home_ui.dart';
import 'package:eco_bici/src/presentation/util/responsive.dart';
import 'package:eco_bici/src/routes/route_generator.dart';
import 'package:flutter/material.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  bool _didPrecacheImages = false;

  void preCacheImages(BuildContext context) {
    precacheImage(
      const AssetImage("assets/images/home/bici_ecobici.png"),
      context,
    );
    precacheImage(
      const AssetImage("assets/images/logos/logo_ecobici.png"),
      context,
    );
    precacheImage(
      const AssetImage("assets/images/stations/station_ecobici.jpeg"),
      context,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecacheImages) {
      return;
    }
    preCacheImages(context);
    _didPrecacheImages = true;
  }

  @override
  Widget build(BuildContext context) {
    responsive = Responsive(context);
    return FutureBuilder(
      future: serviceLocator.allReady(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return MaterialApp(
            theme: ThemeData(fontFamily: 'HelveticaNeue-Medium'),
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.mouse,
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
              },
            ),
            debugShowCheckedModeBanner: false,
            initialRoute: HomeUI.id,
            onGenerateRoute: RouteGenerator.generateRoute,
          );
        } else {
          //return const Center(child: CircularProgressIndicator());
          return Container(color: Colors.white);
        }
      },
    );
  }
}
