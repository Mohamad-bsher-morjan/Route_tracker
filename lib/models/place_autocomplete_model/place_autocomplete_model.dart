import 'place_prediction.dart';

class PlaceAutocompleteModel {
  PlacePrediction? placePrediction;

  PlaceAutocompleteModel({this.placePrediction});

  factory PlaceAutocompleteModel.fromJson(Map<String, dynamic> json) {
    return PlaceAutocompleteModel(
      placePrediction: json['placePrediction'] == null
          ? null
          : PlacePrediction.fromJson(
              json['placePrediction'] as Map<String, dynamic>,
            ),
    );
  }

  Map<String, dynamic> toJson() => {
    'placePrediction': placePrediction?.toJson(),
  };
}
