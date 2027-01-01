import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';
import '../../../shared/data/session_store.dart';

class SavedVehicleApi {
  SavedVehicleApi({http.Client? client, SessionStore? sessionStore})
    : _client = client ?? http.Client(),
      _sessionStore = sessionStore ?? SessionStore();

  final http.Client _client;
  final SessionStore _sessionStore;

  Future<Map<String, String>> _headers() async {
    final token = await _sessionStore.readToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in to manage saved vehicles.');
    }
    return {'Authorization': 'Bearer $token'};
  }

  Future<Set<String>> getIds() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/api/saved-vehicles/'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Could not load saved vehicles.');
    }
    final data = jsonDecode(response.body);
    if (data is! List) {
      throw const FormatException('Invalid saved vehicles response.');
    }
    return data.map((item) {
      if (item is! Map || item['vehicleId'] is! String) {
        throw const FormatException('Invalid saved vehicle.');
      }
      return item['vehicleId'] as String;
    }).toSet();
  }

  Future<void> save(String id) => _update(id, true);

  Future<void> remove(String id) => _update(id, false);

  Future<void> _update(String id, bool save) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/saved-vehicles/')
        .resolve(id);
    final headers = await _headers();
    final response =
        await (save
                ? _client.put(uri, headers: headers)
                : _client.delete(uri, headers: headers))
            .timeout(const Duration(seconds: 20));
    if (response.statusCode != 204) {
      throw Exception('Could not update saved vehicle.');
    }
  }
}
