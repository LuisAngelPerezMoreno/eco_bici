import 'package:dio/dio.dart';
import 'package:eco_bici/globals.dart' as globals;
import 'package:eco_bici/src/data/network/request_interceptor.dart';

class DioModule {
  final Dio _dio = Dio();
  final RequestInterceptor requestInterceptor;

  DioModule({required this.requestInterceptor});

  BaseOptions _dioOptions() {
    BaseOptions opts = BaseOptions();
    opts.baseUrl = globals.baseUrlApi;
    opts.connectTimeout = const Duration(minutes: 2);
    opts.receiveTimeout = const Duration(minutes: 2);
    opts.sendTimeout = const Duration(minutes: 2);
    opts.headers["Content-Type"] = "application/json";
    return opts;
  }

  Dio provideDio() {
    _dio.options = _dioOptions();
    _dio.interceptors.add(requestInterceptor);
    return _dio;
  }
}
