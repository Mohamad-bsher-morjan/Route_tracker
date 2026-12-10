import 'package:material_ui/material_ui.dart';
import 'package:route_tracker_app/models/place_autocomplete_model/place_autocomplete_model.dart';

class CustomListView extends StatelessWidget {
  const new({super.key, required this.places});

  final List<PlaceAutocompleteModel> places;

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
              onPressed: () {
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
