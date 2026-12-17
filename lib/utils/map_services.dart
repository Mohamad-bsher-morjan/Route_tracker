import 'dart:math';

import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:route_tracker_app/config/app_config.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/models/place_details_model/place_details_model.dart';
import 'package:route_tracker_app/models/route_info_model/location.dart';
import 'package:route_tracker_app/models/route_info_model/destination.dart';
import 'package:route_tracker_app/models/route_info_model/lat_lng.dart';
import 'package:route_tracker_app/models/route_info_model/origin.dart';
import 'package:route_tracker_app/models/route_info_model/route_info_model.dart';
import 'package:route_tracker_app/models/routes_model/routes_model.dart';
import 'package:route_tracker_app/utils/google_maps_places_service.dart';
import 'package:route_tracker_app/utils/location_service.dart';
import 'package:route_tracker_app/utils/routes_service.dart';

class MapServices {
  PlacesService placesService = PlacesService();
  LocationService locationService = LocationService();
  RoutesService routesService = RoutesService();

  Future<void> getPredictions({
    required String input,
    required String sessionToken,
    required List<PlaceAutocompleteModel> places,
  }) async {
    if (input.isNotEmpty) {
      var result = await placesService.getPredictions(
        input: input,
        sessionToken: sessionToken,
      );
      places.clear();
      places.addAll(result);
    } else {
      places.clear();
    }
  }

  Future<List<LatLng>> getRouteData({
    required LatLng currentLocation,
    required LatLng destination,
  }) async {
    final routeInfoModel = RouteInfoModel(
      origin: Origin(
        location: Location(
          latLng: LatLngModel(
            latitude: currentLocation.latitude,
            longitude: currentLocation.longitude,
          ),
        ),
      ),
      destination: Destination(
        location: Location(
          latLng: LatLngModel(
            latitude: destination.latitude,
            longitude: destination.longitude,
          ),
        ),
      ),
    );
    RoutesModel routes = await routesService.fetchRoutes(
      routeInfoModel: routeInfoModel,
    );
    PolylinePoints(apiKey: AppConfig.googlePlacesApiKey);
    List<LatLng> points = getDecodedRoute(routes);
    return points;
  }

  List<LatLng> getDecodedRoute(RoutesModel routes) {
    final encoded = routes.routes?.firstOrNull?.polyline?.encodedPolyline;
    if (encoded == null || encoded.isEmpty) {
      return [];
    }

    List<PointLatLng> result = PolylinePoints.decodePolyline(encoded);
    return result.map((e) => LatLng(e.latitude, e.longitude)).toList();
  }

  void displayRoute(
    List<LatLng> points, {
    required Set<Polyline> polylines,
    required GoogleMapController googleMapController,
  }) {
    Polyline polylineRoute = Polyline(
      color: Colors.blue,
      width: 5,
      polylineId: PolylineId('route'),
      points: points,
    );
    polylines.add(polylineRoute);
    LatLngBounds bounds = getLatLngBounds(points);
    googleMapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 16));
  }

  LatLngBounds getLatLngBounds(List<LatLng> points) {
    var southWestLatitude = points.first.latitude;
    var southWestLongitude = points.first.longitude;
    var northEastLatitude = points.first.latitude;
    var northEastLongitude = points.first.longitude;

    for (var point in points) {
      southWestLatitude = min(southWestLatitude, point.latitude);
      southWestLongitude = min(southWestLongitude, point.longitude);
      northEastLatitude = max(northEastLatitude, point.latitude);
      northEastLongitude = max(northEastLongitude, point.longitude);
    }
    return LatLngBounds(
      southwest: LatLng(southWestLatitude, southWestLongitude),
      northeast: LatLng(northEastLatitude, northEastLongitude),
    );
  }

  Future<LatLng> updateCurrentLocation({
    required GoogleMapController googleMapController,
    required Set<Marker> markers,
  }) async {
    var locationData = await locationService.getLocation();
    var currentLocation = LatLng(locationData.latitude, locationData.longitude);
    Marker currentLocationMarker = Marker(
      markerId: MarkerId('My location'),
      position: currentLocation,
    );

    CameraPosition myCuurentCameraPosition = CameraPosition(
      target: currentLocation,
      zoom: 16,
    );
    googleMapController.animateCamera(
      CameraUpdate.newCameraPosition(myCuurentCameraPosition),
    );
    markers.add(currentLocationMarker);
    return currentLocation;
  }

  Future<PlaceDetailsModel> getPlaceDetails({required String place}) async {
   return await placesService.getPlaceDetails(place: place);

  }
}
