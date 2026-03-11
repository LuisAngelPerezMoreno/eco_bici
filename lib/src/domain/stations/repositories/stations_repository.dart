import 'package:eco_bici/src/core/errors/failure.dart';
import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';

abstract class StationsRepository {
  Future<StationsResult> getStations();
}

typedef StationsResult = ({List<StationEntity>? data, Failure? failure});
