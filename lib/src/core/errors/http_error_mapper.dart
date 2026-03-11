import 'package:dio/dio.dart';

import 'app_exception.dart';

class HttpErrorMapper {
  const HttpErrorMapper();

  AppException mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(
          'La solicitud tardó demasiado. Intenta de nuevo.',
        );
      case DioExceptionType.connectionError:
        return const AppException(
          'No fue posible conectar con el servidor. Revisa tu internet.',
        );
      case DioExceptionType.badCertificate:
        return const AppException(
          'No se pudo validar la seguridad de la conexión.',
        );
      case DioExceptionType.cancel:
        return const AppException('La solicitud fue cancelada.');
      case DioExceptionType.badResponse:
        return AppException(_mapStatusCode(statusCode), statusCode: statusCode);
      case DioExceptionType.unknown:
        return AppException(
          'Ocurrió un error inesperado en la conexión.',
          statusCode: statusCode,
        );
    }
  }

  String _mapStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Solicitud inválida al servidor.';
      case 401:
      case 403:
        return 'No tienes permisos para consultar esta información.';
      case 404:
        return 'No encontramos la información solicitada.';
      case 429:
        return 'Demasiadas solicitudes. Intenta de nuevo en un momento.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'El servidor no está disponible por ahora.';
      default:
        return 'No fue posible obtener las estaciones en este momento.';
    }
  }
}
