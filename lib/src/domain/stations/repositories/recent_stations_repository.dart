import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';

abstract class RecentStationsRepository {
  Future<List<StationEntity>> getRecentStations();

  Future<List<StationEntity>> saveRecentStation(StationEntity station);
}
