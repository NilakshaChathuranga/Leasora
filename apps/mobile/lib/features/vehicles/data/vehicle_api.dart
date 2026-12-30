import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';
import 'vehicle_listing.dart';

class VehicleApi {
  VehicleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<VehiclePage> getPage({
    required int page,
    required int pageSize,
    String? query,
    String? type,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/vehicles').replace(
      queryParameters: {
        'page': '$page',
        'pageSize': '$pageSize',
        if (query != null && query.isNotEmpty) 'q': query,
        if (type != null && type != 'All') 'type': type,
      },
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Could not load vehicles.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return VehiclePage(
      items: (data['items'] as List<dynamic>)
          .map((item) => VehicleListing.fromJson(item as Map<String, dynamic>))
          .toList(),
      hasMore: data['hasMore'] as bool,
      types: (data['types'] as List<dynamic>).cast<String>(),
    );
  }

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

class VehiclePage {
  const VehiclePage({
    required this.items,
    required this.hasMore,
    required this.types,
  });

  final List<VehicleListing> items;
  final bool hasMore;
  final List<String> types;
}
