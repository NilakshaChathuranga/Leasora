import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';
import 'vehicle_listing.dart';

class VehicleApi {
  VehicleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<VehicleListing>> getVehicles() async {
    final response = await _client.get(
      Uri.parse('${ApiConfig.baseUrl}/api/vehicles'),
    );

    if (response.statusCode != 200) {
      throw Exception('Could not load vehicles (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('The vehicle response was not a list.');
    }

    return decoded
        .map((item) => VehicleListing.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
