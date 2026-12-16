import 'destination.dart';
import 'origin.dart';

class RouteInfoModel {
  Origin? origin;
  Destination? destination;
  String? travelMode;
  String? routingPreference;
  bool? computeAlternativeRoutes;
  String? languageCode;
  String? units;

  RouteInfoModel({
    required this.origin,
    required this.destination,
    this.travelMode,
    this.routingPreference,
    this.computeAlternativeRoutes,
    this.languageCode,
    this.units,
  });

  factory RouteInfoModel.fromJson(Map<String, dynamic> json) {
    return RouteInfoModel(
      origin: json['origin'] == null
          ? null
          : Origin.fromJson(json['origin'] as Map<String, dynamic>),
      destination: json['destination'] == null
          ? null
          : Destination.fromJson(json['destination'] as Map<String, dynamic>),
      travelMode: json['travelMode'] as String?,
      routingPreference: json['routingPreference'] as String?,
      computeAlternativeRoutes: json['computeAlternativeRoutes'] as bool?,
      languageCode: json['languageCode'] as String?,
      units: json['units'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'origin': origin?.toJson(),
    'destination': destination?.toJson(),
    'travelMode': travelMode,
    'routingPreference': routingPreference,
    'computeAlternativeRoutes': computeAlternativeRoutes,
    'languageCode': languageCode,
    'units': units,
  };
}
