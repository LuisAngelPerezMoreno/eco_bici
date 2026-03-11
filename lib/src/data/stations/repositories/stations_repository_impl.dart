import 'package:eco_bici/src/core/errors/app_exception.dart';
import 'package:eco_bici/src/core/errors/failure.dart';
import 'package:eco_bici/src/data/stations/datasources/stations_remote_data_source.dart';
import 'package:eco_bici/src/domain/stations/repositories/stations_repository.dart';

class StationsRepositoryImpl implements StationsRepository {
  final StationsRemoteDataSource remoteDataSource;

  const StationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<StationsResult> getStations() async {
    try {
      final models = await remoteDataSource.getStations();
      final entities = models
          .map((model) => model.toEntity())
          .toList(growable: false);
      return (data: entities, failure: null);
    } on AppException catch (error) {
      return (
        data: null,
        failure: Failure(
          userMessage: error.message,
          technicalMessage: error.toString(),
        ),
      );
    } catch (error) {
      return (
        data: null,
        failure: Failure(
          userMessage: 'No pudimos cargar las estaciones. Intenta nuevamente.',
          technicalMessage: error.toString(),
        ),
      );
    }
  }
}
