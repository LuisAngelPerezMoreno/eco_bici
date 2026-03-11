import 'package:dio/dio.dart';
import 'package:eco_bici/src/core/errors/http_error_mapper.dart';
import 'package:eco_bici/src/data/network/dio_module.dart';
import 'package:eco_bici/src/data/network/request_interceptor.dart';
import 'package:eco_bici/src/data/preferences/shared_pref_module.dart';
import 'package:eco_bici/src/data/stations/datasources/stations_remote_data_source.dart';
import 'package:eco_bici/src/data/stations/repositories/recent_stations_repository_impl.dart';
import 'package:eco_bici/src/data/stations/repositories/stations_repository_impl.dart';
import 'package:eco_bici/src/domain/stations/repositories/recent_stations_repository.dart';
import 'package:eco_bici/src/domain/stations/repositories/stations_repository.dart';
import 'package:eco_bici/src/domain/stations/usecases/get_stations_use_case.dart';
import 'package:eco_bici/src/domain/stations/usecases/recent_stations_usecases.dart';
import 'package:eco_bici/src/presentation/stations/bloc/list_stations_bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final serviceLocator = GetIt.instance;

Future<void> init() async {
  WidgetsFlutterBinding.ensureInitialized();

  //Preferences
  serviceLocator.registerSingletonAsync<SharedPreferences>(
    () => SharedPreferences.getInstance(),
  );

  serviceLocator.registerSingletonWithDependencies<SharedPreferenceModule>(
    () => SharedPreferenceModule(
      preferences: serviceLocator<SharedPreferences>(),
    ),
    dependsOn: [SharedPreferences],
  );

  //Interceptor
  serviceLocator.registerLazySingleton<RequestInterceptor>(
    () => RequestInterceptor(),
    instanceName: "RequestInterceptor",
  );

  //HttpErrorMapper
  serviceLocator.registerLazySingleton<HttpErrorMapper>(HttpErrorMapper.new);

  //DioModule
  serviceLocator.registerLazySingleton<Dio>(
    () =>
        DioModule(
          requestInterceptor: serviceLocator(
            instanceName: "RequestInterceptor",
          ),
        ).provideDio(),
    instanceName: "DioModule",
  );

  //StationsRemoteDataSource
  serviceLocator.registerLazySingleton<StationsRemoteDataSource>(
    () => StationsRemoteDataSourceImpl(
      dio: serviceLocator<Dio>(instanceName: "DioModule"),
      httpErrorMapper: serviceLocator<HttpErrorMapper>(),
    ),
  );

  //StationsRepository
  serviceLocator.registerLazySingleton<StationsRepository>(
    () => StationsRepositoryImpl(
      remoteDataSource: serviceLocator<StationsRemoteDataSource>(),
    ),
  );

  serviceLocator.registerLazySingleton<RecentStationsRepository>(
    () => RecentStationsRepositoryImpl(
      sharedPreferenceModule: serviceLocator<SharedPreferenceModule>(),
    ),
  );

  //GetStationsUseCase
  serviceLocator.registerLazySingleton<GetStationsUseCase>(
    () => GetStationsUseCase(serviceLocator<StationsRepository>()),
  );

  serviceLocator.registerLazySingleton<GetRecentStationsUseCase>(
    () => GetRecentStationsUseCase(serviceLocator<RecentStationsRepository>()),
  );

  serviceLocator.registerLazySingleton<SaveRecentStationUseCase>(
    () => SaveRecentStationUseCase(serviceLocator<RecentStationsRepository>()),
  );

  //ListStationsBloc
  serviceLocator.registerFactory<ListStationsBloc>(
    () => ListStationsBloc(
      getStationsUseCase: serviceLocator<GetStationsUseCase>(),
      getRecentStationsUseCase: serviceLocator<GetRecentStationsUseCase>(),
      saveRecentStationUseCase: serviceLocator<SaveRecentStationUseCase>(),
    ),
  );
}
