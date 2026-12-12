import 'package:material_ui/material_ui.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';
import 'package:route_tracker_app/utils/google_maps_places_service.dart';

class CustomListView extends StatelessWidget {
  const new({
    super.key,
    required this.places,
    required this.googleMapsPlacesService,
  });

  final List<PlaceAutocompleteModel> places;
  final GoogleMapsPlacesService googleMapsPlacesService;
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
                var placeDetails = await googleMapsPlacesService
                    .getPlaceDetails(
                      place: places[index].placePrediction!.place.toString(),
                    );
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
