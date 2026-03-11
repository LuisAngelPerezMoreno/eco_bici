import 'dart:convert';

import 'package:eco_bici/src/data/preferences/shared_pref_module.dart';
import 'package:eco_bici/src/data/stations/models/station_model.dart';
import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/domain/stations/repositories/recent_stations_repository.dart';

class RecentStationsRepositoryImpl implements RecentStationsRepository {
  final SharedPreferenceModule sharedPreferenceModule;

  const RecentStationsRepositoryImpl({required this.sharedPreferenceModule});

  @override
  Future<List<StationEntity>> getRecentStations() async {
    final recentStations =
        await sharedPreferenceModule.getRecentSearchesStations() ?? [];

    return recentStations
        .map((model) => model.toEntity())
        .toList(growable: false);
  }

  @override
  Future<List<StationEntity>> saveRecentStation(StationEntity station) async {
    final recentStations =
        await sharedPreferenceModule.getRecentSearchesStations() ?? [];

    final existingIndex = recentStations.indexWhere((r) => r.id == station.id);
    final stationToAdd =
        existingIndex != -1
            ? recentStations[existingIndex]
            : StationModel.fromEntity(station);

    // si ya existe la sube al inicio; máx 5 recientes guardados
    final updatedRecentStations = [
      stationToAdd,
      ...recentStations.where((r) => r.id != station.id),
    ].take(5).toList(growable: false);

    await sharedPreferenceModule.saveRecentSearchesStations(
      jsonEncode(updatedRecentStations),
    );

    return updatedRecentStations
        .map((model) => model.toEntity())
        .toList(growable: false);
  }
}
