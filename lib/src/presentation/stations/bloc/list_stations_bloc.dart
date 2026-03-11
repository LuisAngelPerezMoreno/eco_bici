import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';
import 'package:eco_bici/src/domain/stations/usecases/get_stations_use_case.dart';
import 'package:eco_bici/src/domain/stations/usecases/recent_stations_usecases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'list_stations_event.dart';
part 'list_stations_state.dart';

// 10 por página, requerimiento inicial
const int _pageSize = 10;

class ListStationsBloc extends Bloc<ListStationsEvent, ListStationsState> {
  final GetStationsUseCase getStationsUseCase;
  final GetRecentStationsUseCase getRecentStationsUseCase;
  final SaveRecentStationUseCase saveRecentStationUseCase;

  ListStationsBloc({
    required this.getStationsUseCase,
    required this.getRecentStationsUseCase,
    required this.saveRecentStationUseCase,
  }) : super(ListStationsState.initial()) {
    on<StationsRequested>(_onStationsRequested);
    on<StationsSearchChanged>(_onStationsSearchChanged);
    on<StationsOnlyAvailableChanged>(_onStationsOnlyAvailableChanged);
    on<StationsLoadMoreRequested>(_onStationsLoadMoreRequested);
    on<StationsNavigationRequested>(_onStationsNavigationRequested);
    on<StationsNavigationHandled>(_onStationsNavigationHandled);
  }

  Future<void> _onStationsRequested(
    StationsRequested event,
    Emitter<ListStationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final recentSearchesStations = await getRecentStationsUseCase();

    final result = await getStationsUseCase();

    if (result.failure != null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: result.failure!.userMessage,
          allStations: const [],
          visibleStations: const [],
          canLoadMore: false,
          recentSearchesStations: recentSearchesStations,
        ),
      );
      return;
    }

    final loadedStations = result.data ?? const <StationEntity>[];
    _applyFiltersAndPaging(
      emit: emit,
      allStations: loadedStations,
      onlyAvailable: state.onlyAvailable,
      searchText: state.searchText,
      requestedCount: _pageSize,
      isLoading: false,
      recentSearchesStations: recentSearchesStations,
    );
  }

  void _onStationsSearchChanged(
    StationsSearchChanged event,
    Emitter<ListStationsState> emit,
  ) {
    _applyFiltersAndPaging(
      emit: emit,
      allStations: state.allStations,
      onlyAvailable: state.onlyAvailable,
      searchText: event.value,
      requestedCount: _pageSize,
      isLoading: state.isLoading,
      recentSearchesStations: state.recentSearchesStations,
    );
  }

  void _onStationsOnlyAvailableChanged(
    StationsOnlyAvailableChanged event,
    Emitter<ListStationsState> emit,
  ) {
    _applyFiltersAndPaging(
      emit: emit,
      allStations: state.allStations,
      onlyAvailable: event.onlyAvailable,
      searchText: state.searchText,
      requestedCount: _pageSize,
      isLoading: state.isLoading,
      recentSearchesStations: state.recentSearchesStations,
    );
  }

  void _onStationsLoadMoreRequested(
    StationsLoadMoreRequested event,
    Emitter<ListStationsState> emit,
  ) {
    if (!state.canLoadMore) return;

    _applyFiltersAndPaging(
      emit: emit,
      allStations: state.allStations,
      onlyAvailable: state.onlyAvailable,
      searchText: state.searchText,
      requestedCount: state.visibleStations.length + _pageSize,
      isLoading: state.isLoading,
      recentSearchesStations: state.recentSearchesStations,
    );
  }

  Future<void> _onStationsNavigationRequested(
    StationsNavigationRequested event,
    Emitter<ListStationsState> emit,
  ) async {
    StationEntity? stationToOpen;

    // busca primero en la lista principal, si no está intenta en recientes
    for (final station in state.allStations) {
      if (station.id == event.stationId) {
        stationToOpen = station;
        break;
      }
    }

    stationToOpen ??= _findRecentStationById(event.stationId);

    if (stationToOpen == null) {
      return;
    }

    final recentSearchesStations = await saveRecentStationUseCase(
      stationToOpen,
    );

    emit(
      state.copyWith(
        stationToOpen: stationToOpen,
        recentSearchesStations: recentSearchesStations,
      ),
    );
  }

  void _onStationsNavigationHandled(
    StationsNavigationHandled event,
    Emitter<ListStationsState> emit,
  ) {
    emit(state.copyWith(clearStationToOpen: true));
  }

  void _applyFiltersAndPaging({
    required Emitter<ListStationsState> emit,
    required List<StationEntity> allStations,
    required bool onlyAvailable,
    required String searchText,
    required int requestedCount,
    required bool isLoading,
    required List<StationEntity> recentSearchesStations,
  }) {
    // normaliza el texto para búsqueda case-insensitive sin espacios extra
    final normalized = searchText.trim().toLowerCase();

    final filtered = allStations
        .where((station) {
          if (onlyAvailable && !station.hasAvailableBikes) {
            return false;
          }
          if (normalized.isEmpty) {
            return true;
          }
          return station.name.toLowerCase().contains(normalized);
        })
        .toList(growable: false);

    final safeCount =
        requestedCount > filtered.length ? filtered.length : requestedCount;
    final visible = filtered.take(safeCount).toList(growable: false);

    emit(
      state.copyWith(
        isLoading: isLoading,
        clearError: true,
        allStations: allStations,
        visibleStations: visible,
        onlyAvailable: onlyAvailable,
        searchText: searchText,
        canLoadMore: visible.length < filtered.length,
        recentSearchesStations: recentSearchesStations,
      ),
    );
  }

  StationEntity? _findRecentStationById(String stationId) {
    for (final station in state.recentSearchesStations) {
      if (station.id == stationId) {
        return station;
      }
    }
    return null;
  }
}
