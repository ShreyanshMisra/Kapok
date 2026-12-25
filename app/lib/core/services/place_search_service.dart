import 'dart:convert';

import 'package:http/http.dart' as http;

/// A place found by the map's search bar.
typedef PlaceResult = ({String name, double latitude, double longitude});

/// Searches addresses and places with the Mapbox Geocoding API.
class PlaceSearchService {
  PlaceSearchService({required String accessToken, http.Client? client})
    : _accessToken = accessToken,
      _client = client ?? http.Client();

  final String _accessToken;
  final http.Client _client;

  /// Matches for [query], best first. Throws if the request fails.
  Future<List<PlaceResult>> search(String query) async {
    final uri = Uri(
      scheme: 'https',
      host: 'api.mapbox.com',
      // As segments, so a slash in "12 1/2 Main St" is escaped. A semicolon
      // would separate two searches, which this endpoint refuses.
      pathSegments: [
        'geocoding',
        'v5',
        'mapbox.places',
        '${query.replaceAll(';', ' ')}.json',
      ],
      queryParameters: {'access_token': _accessToken, 'limit': '5'},
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw http.ClientException('Search failed: ${response.statusCode}');
    }
    final body = json.decode(response.body) as Map<String, dynamic>;
    return [
      for (final feature in body['features'] as List? ?? const [])
        if (feature case {
          'place_name': final String name,
          'center': [final num longitude, final num latitude, ...],
        })
          (
            name: name,
            latitude: latitude.toDouble(),
            longitude: longitude.toDouble(),
          ),
    ];
  }
}
