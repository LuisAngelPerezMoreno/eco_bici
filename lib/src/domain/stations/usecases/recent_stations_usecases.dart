import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/domain/stations/repositories/recent_stations_repository.dart';

class GetRecentStationsUseCase {
  final RecentStationsRepository repository;

  const GetRecentStationsUseCase(this.repository);

  Future<List<StationEntity>> call() => repository.getRecentStations();
}

class SaveRecentStationUseCase {
  final RecentStationsRepository repository;

  const SaveRecentStationUseCase(this.repository);

  Future<List<StationEntity>> call(StationEntity station) {
    return repository.saveRecentStation(station);
  }
}
