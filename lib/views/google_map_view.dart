import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/utils/google_maps_places_service.dart';
import 'package:route_tracker_app/utils/location_service.dart';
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
  late GoogleMapsPlacesService googleMapsPlacesService;
  late CameraPosition initialCameraPosition;
  late LocationService locationService;
  late TextEditingController textEditingController;
  late GoogleMapController googleMapController;
  late Uuid uuid;
  Set<Marker> markers = {};
  List<PlaceAutocompleteModel> places = [];
  @override
  void initState() {
    uuid = const Uuid();
    googleMapsPlacesService = GoogleMapsPlacesService();
    textEditingController = TextEditingController();
    initialCameraPosition = const CameraPosition(zoom: 0, target: LatLng(0, 0));
    locationService = LocationService();
    fetchPredictions();
    super.initState();
  }

  void fetchPredictions() {
    textEditingController.addListener(() async {
      sessionToken ??= uuid.v4();
      print(sessionToken);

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
                    onPlaceSelected: (placeDetailsModel) {
                      textEditingController.clear();
                      places.clear();
                      sessionToken = null;
                      setState(() {});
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
      LatLng currentPosition = LatLng(
        locationData.latitude,
        locationData.longitude,
      );
      Marker currentLocationMarker = Marker(
        markerId: MarkerId('My location'),
        position: currentPosition,
      );

      CameraPosition myCuurentCameraPosition = CameraPosition(
        target: currentPosition,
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
}

//create text field
//listen to the text field
//serach place
//display results
//create route between 2 locations
