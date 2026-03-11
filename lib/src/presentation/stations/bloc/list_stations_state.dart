part of 'list_stations_bloc.dart';

class ListStationsState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<StationEntity> allStations;
  final List<StationEntity> visibleStations;
  final StationEntity? stationToOpen;
  final bool onlyAvailable;
  final String searchText;
  final bool canLoadMore;
  final List<StationEntity> recentSearchesStations;

  const ListStationsState({
    required this.isLoading,
    required this.errorMessage,
    required this.allStations,
    required this.visibleStations,
    required this.stationToOpen,
    required this.onlyAvailable,
    required this.searchText,
    required this.canLoadMore,
    required this.recentSearchesStations,
  });

  factory ListStationsState.initial() {
    return const ListStationsState(
      isLoading: false,
      errorMessage: null,
      allStations: [],
      visibleStations: [],
      stationToOpen: null,
      onlyAvailable: false,
      searchText: '',
      canLoadMore: false,
      recentSearchesStations: [],
    );
  }

  ListStationsState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    List<StationEntity>? allStations,
    List<StationEntity>? visibleStations,
    StationEntity? stationToOpen,
    bool clearStationToOpen = false,
    bool? onlyAvailable,
    String? searchText,
    bool? canLoadMore,
    List<StationEntity>? recentSearchesStations,
  }) {
    return ListStationsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      allStations: allStations ?? this.allStations,
      visibleStations: visibleStations ?? this.visibleStations,
      stationToOpen:
          clearStationToOpen ? null : (stationToOpen ?? this.stationToOpen),
      onlyAvailable: onlyAvailable ?? this.onlyAvailable,
      searchText: searchText ?? this.searchText,
      canLoadMore: canLoadMore ?? this.canLoadMore,
      recentSearchesStations:
          recentSearchesStations ?? this.recentSearchesStations,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    errorMessage,
    allStations,
    visibleStations,
    stationToOpen,
    onlyAvailable,
    searchText,
    canLoadMore,
    recentSearchesStations,
  ];
}
