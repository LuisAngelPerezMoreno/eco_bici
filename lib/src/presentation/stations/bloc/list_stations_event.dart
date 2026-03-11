part of 'list_stations_bloc.dart';

sealed class ListStationsEvent {}

class StationsRequested extends ListStationsEvent {}

class StationsSearchChanged extends ListStationsEvent {
  final String value;

  StationsSearchChanged(this.value);
}

class StationsOnlyAvailableChanged extends ListStationsEvent {
  final bool onlyAvailable;

  StationsOnlyAvailableChanged(this.onlyAvailable);
}

class StationsLoadMoreRequested extends ListStationsEvent {}

class StationsNavigationRequested extends ListStationsEvent {
  final String stationId;

  StationsNavigationRequested(this.stationId);
}

class StationsNavigationHandled extends ListStationsEvent {}
