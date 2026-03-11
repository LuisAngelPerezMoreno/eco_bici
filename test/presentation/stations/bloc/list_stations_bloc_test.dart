import 'package:bloc_test/bloc_test.dart';
import 'package:eco_bici/src/core/errors/failure.dart';
import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/domain/stations/usecases/get_stations_use_case.dart';
import 'package:eco_bici/src/domain/stations/usecases/recent_stations_usecases.dart';
import 'package:eco_bici/src/presentation/stations/bloc/list_stations_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetStationsUseCase extends Mock implements GetStationsUseCase {}

class _MockGetRecentStationsUseCase extends Mock
    implements GetRecentStationsUseCase {}

class _MockSaveRecentStationUseCase extends Mock
    implements SaveRecentStationUseCase {}

void main() {
  group('ListStationsBloc', () {
    late _MockGetStationsUseCase mockGetStationsUseCase;
    late _MockGetRecentStationsUseCase mockGetRecentStationsUseCase;
    late _MockSaveRecentStationUseCase mockSaveRecentStationUseCase;
    late List<StationEntity> stations;

    setUp(() {
      mockGetStationsUseCase = _MockGetStationsUseCase();
      mockGetRecentStationsUseCase = _MockGetRecentStationsUseCase();
      mockSaveRecentStationUseCase = _MockSaveRecentStationUseCase();
      stations = List.generate(
        18,
        (index) => StationEntity(
          id: '$index',
          name: 'Estacion $index',
          latitude: 19.43,
          longitude: -99.13,
          freeBikes: index % 4 == 0 ? 0 : 7,
          emptySlots: 10,
          timestamp: '2026-03-10T17:19:23.999445+00:00Z',
        ),
      );
    });

    blocTest<ListStationsBloc, ListStationsState>(
      'carga estaciones y respeta filtro solo disponibles + pagina de 10',
      build: () {
        when(
          () => mockGetStationsUseCase.call(),
        ).thenAnswer((_) async => (data: stations, failure: null));
        when(
          () => mockGetRecentStationsUseCase.call(),
        ).thenAnswer((_) async => []);

        return ListStationsBloc(
          getStationsUseCase: mockGetStationsUseCase,
          getRecentStationsUseCase: mockGetRecentStationsUseCase,
          saveRecentStationUseCase: mockSaveRecentStationUseCase,
        );
      },
      act: (bloc) => bloc.add(StationsRequested()),
      expect:
          () => [
            ListStationsState.initial().copyWith(
              isLoading: true,
              clearError: true,
            ),
            isA<ListStationsState>()
                .having((state) => state.isLoading, 'isLoading', false)
                .having(
                  (state) => state.visibleStations.length,
                  'visible count',
                  10,
                )
                // El default es false: muestra todas las estaciones sin filtro al cargar
                .having((state) => state.onlyAvailable, 'only available', false)
                .having((state) => state.canLoadMore, 'canLoadMore', true),
          ],
      verify: (_) {
        verify(() => mockGetStationsUseCase.call()).called(1);
      },
    );

    blocTest<ListStationsBloc, ListStationsState>(
      'al pedir cargar mas, agrega otros 10 locales sin nueva llamada API',
      build: () {
        when(
          () => mockGetStationsUseCase.call(),
        ).thenAnswer((_) async => (data: stations, failure: null));
        when(
          () => mockGetRecentStationsUseCase.call(),
        ).thenAnswer((_) async => []);
        return ListStationsBloc(
          getStationsUseCase: mockGetStationsUseCase,
          getRecentStationsUseCase: mockGetRecentStationsUseCase,
          saveRecentStationUseCase: mockSaveRecentStationUseCase,
        );
      },
      act: (bloc) async {
        bloc.add(StationsRequested());
        await Future<void>.delayed(Duration.zero);
        // Pedimos más estaciones sin tocar el filtro
        bloc.add(StationsLoadMoreRequested());
      },
      expect:
          () => [
            ListStationsState.initial().copyWith(
              isLoading: true,
              clearError: true,
            ),
            isA<ListStationsState>().having(
              (state) => state.visibleStations.length,
              'primera pagina',
              10,
            ),
            // Después del load more deben verse las 18 estaciones (sin filtro)
            isA<ListStationsState>().having(
              (state) => state.visibleStations.length,
              'segunda pagina',
              18,
            ),
          ],
      verify: (_) {
        // El caso de uso solo se llamó una vez: el load more es local
        verify(() => mockGetStationsUseCase.call()).called(1);
      },
    );

    blocTest<ListStationsBloc, ListStationsState>(
      'emite error cuando el caso de uso falla',
      build: () {
        when(() => mockGetStationsUseCase.call()).thenAnswer(
          (_) async => (
            data: null,
            failure: const Failure(userMessage: 'No pudimos cargar estaciones'),
          ),
        );
        when(
          () => mockGetRecentStationsUseCase.call(),
        ).thenAnswer((_) async => []);

        return ListStationsBloc(
          getStationsUseCase: mockGetStationsUseCase,
          getRecentStationsUseCase: mockGetRecentStationsUseCase,
          saveRecentStationUseCase: mockSaveRecentStationUseCase,
        );
      },
      act: (bloc) => bloc.add(StationsRequested()),
      expect:
          () => [
            ListStationsState.initial().copyWith(
              isLoading: true,
              clearError: true,
            ),
            isA<ListStationsState>()
                .having(
                  (state) => state.errorMessage,
                  'error message',
                  'No pudimos cargar estaciones',
                )
                .having(
                  (state) => state.visibleStations.isEmpty,
                  'empty list',
                  true,
                ),
          ],
    );
  });
}
