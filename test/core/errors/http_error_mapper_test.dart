import 'package:dio/dio.dart';
import 'package:eco_bici/src/core/errors/http_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = HttpErrorMapper();

  group('HttpErrorMapper', () {
    test('mapea timeout a mensaje amigable', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/v2/networks/ecobici'),
        type: DioExceptionType.connectionTimeout,
      );

      final mapped = mapper.mapDioException(error);

      expect(mapped.message, 'La solicitud tardó demasiado. Intenta de nuevo.');
    });

    test('mapea 404 a mensaje entendible para usuario', () {
      final requestOptions = RequestOptions(path: '/v2/networks/ecobici');
      final error = DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: requestOptions, statusCode: 404),
      );

      final mapped = mapper.mapDioException(error);

      expect(mapped.message, 'No encontramos la información solicitada.');
      expect(mapped.statusCode, 404);
    });
  });
}
