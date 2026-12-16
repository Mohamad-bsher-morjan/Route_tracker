import 'dart:math';

import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:route_tracker_app/config/app_config.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/models/route_info_model/destination.dart';
import 'package:route_tracker_app/models/route_info_model/lat_lng.dart';
import 'package:route_tracker_app/models/route_info_model/location.dart';
import 'package:route_tracker_app/models/route_info_model/origin.dart';
import 'package:route_tracker_app/models/route_info_model/route_info_model.dart';
import 'package:route_tracker_app/models/routes_model/route.dart';
import 'package:route_tracker_app/models/routes_model/routes_model.dart';
import 'package:route_tracker_app/utils/google_maps_places_service.dart';
import 'package:route_tracker_app/utils/location_service.dart';
import 'package:route_tracker_app/utils/routes_service.dart';
import 'package:route_tracker_app/widgets/custom_list_view.dart';
import 'package:route_tracker_app/widgets/custom_text_field.dart';
import 'package:uuid/uuid.dart';

class GoogleMapView extends StatefulWidget {
  const GoogleMapView({super.key});

  @override
  State<GoogleMapView> createState() => _GoogleMapViewState();
}

class _GoogleMapViewState extends State<GoogleMapView> {
  String? sessionToken;
  late RoutesService routesService;
  late LatLng currentLocation;
  late LatLng destination;
  late GoogleMapsPlacesService googleMapsPlacesService;
  late CameraPosition initialCameraPosition;
  late LocationService locationService;
  late TextEditingController textEditingController;
  late GoogleMapController googleMapController;
  late Uuid uuid;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  List<PlaceAutocompleteModel> places = [];
  @override
  void initState() {
    uuid = const Uuid();
    googleMapsPlacesService = GoogleMapsPlacesService();
    textEditingController = TextEditingController();
    initialCameraPosition = const CameraPosition(zoom: 0, target: LatLng(0, 0));
    locationService = LocationService();
    routesService = RoutesService();
    fetchPredictions();
    super.initState();
  }

  void fetchPredictions() {
    textEditingController.addListener(() async {
      sessionToken ??= uuid.v4();

      final input = textEditingController.text.trim();
      if (input.isEmpty) {
        setState(() {
          places.clear();
        });
        return;
      }
      final result = await googleMapsPlacesService.getPredictions(
        input: input,
        sessionToken: sessionToken!,
      );
      if (textEditingController.text.trim() != input) {
        return;
      }
      setState(() {
        places.clear();
        places.addAll(result);
      });
    });
  }

  @override
  void dispose() {
    textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          polylines: polylines,
          markers: markers,
          onMapCreated: (controller) {
            googleMapController = controller;
            updateCurrentLocation();
          },
          zoomControlsEnabled: false,
          initialCameraPosition: initialCameraPosition,
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(textEditingController: textEditingController),
              if (places.isNotEmpty) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: CustomListView(
                    onPlaceSelected: (placeDetailsModel) async {
                      FocusScope.of(context).unfocus();
                      textEditingController.clear();
                      places.clear();
                      sessionToken = null;
                      setState(() {});

                      final lat = placeDetailsModel.location?.latitude;
                      final lng = placeDetailsModel.location?.longitude;
                      if (lat == null || lng == null) {
                        // Optional: show a message/snackbar that location is unavailable
                        return;
                      }

                      destination = LatLng(lat, lng);
                      var points = await getRouteData();
                      if (points.isEmpty) {
                        // Optional: show a message that no route was found
                        return;
                      }
                      displayRoute(points);
                    },
                    places: places,
                    googleMapsPlacesService: googleMapsPlacesService,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void updateCurrentLocation() async {
    try {
      var locationData = await locationService.getLocation();
      currentLocation = LatLng(locationData.latitude, locationData.longitude);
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
      setState(() {});
    } on LocationServiceException catch (e) {
      // TODO
    } on LocationPermissionException catch (e) {
      //TODO
    } catch (e) {
      //TODO
    }
  }

  Future<List<LatLng>> getRouteData() async {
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

  void displayRoute(List<LatLng> points) {
    Polyline polylineRoute = Polyline(
      color: Colors.blue,
      width: 5,
      polylineId: PolylineId('route'),
      points: points,
    );
    polylines.add(polylineRoute);
    LatLngBounds bounds = getLatLngBounds(points);
    googleMapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 16));
    setState(() {});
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
}
