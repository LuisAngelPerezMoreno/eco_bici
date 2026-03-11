import 'package:eco_bici/src/domain/stations/repositories/stations_repository.dart';

class GetStationsUseCase {
  final StationsRepository repository;

  const GetStationsUseCase(this.repository);

  Future<StationsResult> call() => repository.getStations();
}
