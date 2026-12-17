import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/utils/location_service.dart';
import 'package:route_tracker_app/utils/map_services.dart';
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
  late MapServices mapServices;
  late LatLng currentLocation;
  late LatLng destination;
  late CameraPosition initialCameraPosition;
  late TextEditingController textEditingController;
  late GoogleMapController googleMapController;
  late Uuid uuid;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  List<PlaceAutocompleteModel> places = [];
  Timer? debounce;
  @override
  void initState() {
    uuid = const Uuid();
    mapServices = MapServices();
    textEditingController = TextEditingController();
    initialCameraPosition = const CameraPosition(zoom: 0, target: LatLng(0, 0));
    fetchPredictions();
    super.initState();
  }

  void fetchPredictions() {
    textEditingController.addListener(() {
      if (debounce?.isActive ?? false) {
        debounce?.cancel();
      }
      debounce = Timer(const Duration(microseconds: 100), () async {
        sessionToken ??= uuid.v4();

        final input = textEditingController.text.trim();
        await mapServices.getPredictions(
          input: input,
          sessionToken: sessionToken!,
          places: places,
        );
        setState(() {});
      });
    });
  }

  @override
  void dispose() {
    textEditingController.dispose();
    debounce?.cancel();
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
                        return;
                      }

                      destination = LatLng(lat, lng);
                      var points = await mapServices.getRouteData(
                        currentLocation: currentLocation,
                        destination: destination,
                      );
                      if (points.isEmpty) {
                        return;
                      }
                      mapServices.displayRoute(
                        points,
                        polylines: polylines,
                        googleMapController: googleMapController,
                      );
                      setState(() {});
                    },
                    places: places,
                    mapServices: mapServices,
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
      currentLocation = await mapServices.updateCurrentLocation(
        googleMapController: googleMapController,
        markers: markers,
      );
      setState(() {});
    } on LocationServiceException catch (e) {
      // TODO
    } on LocationPermissionException catch (e) {
      //TODO
    } catch (e) {
      //TODO
    }
  }
}
