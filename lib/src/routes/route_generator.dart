import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/presentation/home/home_ui.dart';
import 'package:eco_bici/src/presentation/stations/detail/station_detail_ui.dart';
import 'package:eco_bici/src/presentation/stations/list_stations_ui.dart';
import 'package:eco_bici/src/routes/route_error.dart';
import 'package:flutter/material.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case HomeUI.id:
        return MaterialPageRoute(builder: (_) => const HomeUI());

      case ListStationsUI.id:
        return MaterialPageRoute(builder: (_) => const ListStationsUI());

      case StationDetailUI.id:
        return MaterialPageRoute(
          builder: (_) => StationDetailUI(station: args as StationEntity),
        );

      default:
        return ErrorRouter.errorRoute();
    }
  }
}
