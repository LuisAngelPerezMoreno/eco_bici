import 'package:dio/dio.dart';
import 'package:eco_bici/globals.dart' as globals;

class RequestInterceptor extends Interceptor {
  RequestInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.baseUrl = globals.baseUrlApi;
    options.contentType = Headers.jsonContentType;
    options.headers["version"] = "1.0.0";
    return super.onRequest(options, handler);
  }
}
