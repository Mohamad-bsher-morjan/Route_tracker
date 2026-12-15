import 'dart:convert';

import 'package:route_tracker_app/config/app_config.dart';
import 'package:route_tracker_app/helper/api.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/models/place_details_model/place_details_model.dart';

class GoogleMapsPlacesService {
  final String baseUrl = 'https://places.googleapis.com/v1';
  Future<List<PlaceAutocompleteModel>> getPredictions({
    required String input,
    required String sessionToken,
  }) async {
    if (input.trim().isEmpty) return [];

    final response = await Api().post(
      url: '$baseUrl/places:autocomplete',
      body: jsonEncode({'input': input, 'sessionToken': sessionToken}),

      extraHeaders: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': AppConfig.googlePlacesApiKey,
      },
    );

    final data =
        (response as Map<String, dynamic>)['suggestions'] as List? ?? [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(PlaceAutocompleteModel.fromMap)
        .where((m) => m.placePrediction?.text?.text != null)
        .toList();
  }

  Future<PlaceDetailsModel> getPlaceDetails({required String place}) async {
    if (place.trim().isEmpty) {
      throw ArgumentError('place is required');
    }
    final response = await Api().get(
      url: '$baseUrl/$place',
      extraHeaders: {
        'X-Goog-Api-Key': AppConfig.googlePlacesApiKey,
        'X-Goog-FieldMask': 'id,displayName,formattedAddress,location',
      },
    );

    return PlaceDetailsModel.fromJson(response as Map<String, dynamic>);
  }
}
