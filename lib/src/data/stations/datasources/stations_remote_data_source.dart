import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eco_bici/src/core/errors/app_exception.dart';
import 'package:eco_bici/src/core/errors/http_error_mapper.dart';
import 'package:eco_bici/src/data/stations/models/station_model.dart';
import 'package:flutter/foundation.dart';

abstract class StationsRemoteDataSource {
  Future<List<StationModel>> getStations();
}

class StationsRemoteDataSourceImpl implements StationsRemoteDataSource {
  final Dio dio;
  final HttpErrorMapper httpErrorMapper;

  const StationsRemoteDataSourceImpl({
    required this.dio,
    required this.httpErrorMapper,
  });

  @override
  Future<List<StationModel>> getStations() async {
    try {
      final response = await dio.get('/v2/networks/ecobici');
      final payload = jsonEncode(response.data);
      // parse en isolate para no bloquear el main thread con listas grandes
      return compute(_parseStationsPayload, payload);
    } on DioException catch (error) {
      throw httpErrorMapper.mapDioException(error);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(
        'No fue posible procesar el listado de estaciones.',
      );
    }
  }
}

List<StationModel> _parseStationsPayload(String payload) {
  final decoded = jsonDecode(payload) as Map<String, dynamic>;
  final network = decoded['network'] as Map<String, dynamic>?;
  final stations = network?['stations'] as List<dynamic>?;

  if (stations == null) {
    throw const AppException('La respuesta no contiene estaciones.');
  }

  return stations
      .whereType<Map<String, dynamic>>()
      .map(StationModel.fromJson)
      .toList(growable: false);
}
