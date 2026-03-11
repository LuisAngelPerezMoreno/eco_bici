import 'dart:convert';

import 'package:eco_bici/src/data/stations/models/station_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceModule {
  final SharedPreferences preferences;

  static const _recentSearchesStations = "recent_searches_stations";

  SharedPreferenceModule({required this.preferences});

  Future<void> saveRecentSearchesStations(
    String recentSearchesStationsInJson,
  ) async {
    await preferences.setString(
      _recentSearchesStations,
      recentSearchesStationsInJson,
    );
  }

  Future<List<StationModel>?> getRecentSearchesStations() async {
    await preferences.reload();
    final recentSearchesStationsInJson = preferences.getString(
      _recentSearchesStations,
    );
    if (recentSearchesStationsInJson != null) {
      return List<StationModel>.from(
        jsonDecode(
          recentSearchesStationsInJson,
        ).map((x) => StationModel.fromJson(x)),
      );
    }

    return null;
  }

  Future<void> clearPreferences() async {
    await preferences.remove(_recentSearchesStations);
  }
}
