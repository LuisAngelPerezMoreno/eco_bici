import 'package:eco_bici/src/domain/stations/entities/station_entity.dart';

class StationModel {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int freeBikes;
  final int emptySlots;
  final String timestamp;

  const StationModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.freeBikes,
    required this.emptySlots,
    required this.timestamp,
  });

  factory StationModel.fromJson(Map<String, dynamic> json) {
    return StationModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Sin nombre').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      freeBikes: (json['free_bikes'] as num?)?.toInt() ?? 0,
      emptySlots: (json['empty_slots'] as num?)?.toInt() ?? 0,
      timestamp: (json['timestamp'] ?? '').toString(),
    );
  }

  factory StationModel.fromEntity(StationEntity entity) {
    return StationModel(
      id: entity.id,
      name: entity.name,
      latitude: entity.latitude,
      longitude: entity.longitude,
      freeBikes: entity.freeBikes,
      emptySlots: entity.emptySlots,
      timestamp: entity.timestamp,
    );
  }

  StationEntity toEntity() {
    return StationEntity(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      freeBikes: freeBikes,
      emptySlots: emptySlots,
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "latitude": latitude,
    "longitude": longitude,
  };
}
