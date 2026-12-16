import 'dart:convert';

import 'package:route_tracker_app/config/app_config.dart';
import 'package:route_tracker_app/helper/api.dart';
import 'package:route_tracker_app/models/route_info_model/route_info_model.dart';
import 'package:route_tracker_app/models/routes_model/routes_model.dart';

class RoutesService {
  final String baseUrl =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  Future<RoutesModel> fetchRoutes({
    required RouteInfoModel routeInfoModel,
  }) async {
    final result = await Api().post(
      url: baseUrl,
      body: jsonEncode(routeInfoModel.toJson()),
      extraHeaders: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': AppConfig.googlePlacesApiKey,
        'X-Goog-FieldMask': 'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
      },
    );
    return RoutesModel.fromJson(result);
  }
}
