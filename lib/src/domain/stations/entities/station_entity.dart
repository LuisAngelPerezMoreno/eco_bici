import 'package:equatable/equatable.dart';

class StationEntity extends Equatable {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int freeBikes;
  final int emptySlots;
  final String timestamp;

  const StationEntity({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.freeBikes,
    required this.emptySlots,
    required this.timestamp,
  });

  bool get hasAvailableBikes => freeBikes > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    latitude,
    longitude,
    freeBikes,
    emptySlots,
    timestamp,
  ];
}
