import 'package:material_ui/material_ui.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/models/place_details_model/place_details_model.dart';
import 'package:route_tracker_app/utils/google_maps_places_service.dart';

class CustomListView extends StatelessWidget {
  const CustomListView({
    super.key,
    required this.places,
    required this.googleMapsPlacesService,
    required this.onPlaceSelected,
  });

  final List<PlaceAutocompleteModel> places;
  final Function(PlaceDetailsModel) onPlaceSelected;
  final GoogleMapsPlacesService googleMapsPlacesService;

  // Future<void> _selectPlace(int index) async {
  //   final place = places[index].placePrediction?.place;
  //   debugPrint('TAP index=$index place=$place');

  //   if (place == null || place.isEmpty) {
  //     debugPrint('No place id for this suggestion');
  //     return;
  //   }

  //   try {
  //     final details = await googleMapsPlacesService.getPlaceDetails(
  //       place: place,
  //     );
  //     debugPrint('DETAILS formattedAddress=${details.formattedAddress}');
  //     onPlaceSelected(details);
  //   } catch (e, st) {
  //     debugPrint('getPlaceDetails failed: $e\n$st');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          final prediction = places[index].placePrediction!;
          return ListTile(
            leading: const Icon(Icons.location_on, color: Colors.grey),
            title: Text(prediction.text?.text ?? ''),
            trailing: IconButton(
              icon: const Icon(Icons.north_west, size: 20),
              onPressed: () async {
                final place = prediction.place;
                if (place == null || place.isEmpty) return;

                final placeDetails = await googleMapsPlacesService
                    .getPlaceDetails(place: place);
                onPlaceSelected(placeDetails);
              },
            ),
            onTap: () {},
          );
        },
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemCount: places.length,
      ),
    );
  }
}
