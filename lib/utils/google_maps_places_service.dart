import 'dart:convert';

import 'package:route_tracker_app/config/app_config.dart';
import 'package:route_tracker_app/helper/api.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';

class GoogleMapsPlacesService {
  final String baseUrl = 'https://places.googleapis.com/v1';
  Future<List<PlaceAutocompleteModel>> getPredictions({
    required String input,
  }) async {
    if (input.trim().isEmpty) return [];

    final response = await Api().post(
      url: '$baseUrl/places:autocomplete',
      body: jsonEncode({'input': input}),
      extraHeaders: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': AppConfig.googlePlacesApiKey,
      },
    );

    final data = response['suggestions'] as List? ?? [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(PlaceAutocompleteModel.fromMap)
        .where((m) => m.placePrediction?.text?.text != null)
        .toList();
  }
}
