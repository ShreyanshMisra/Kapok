import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:kapok_app/core/services/place_search_service.dart';

void main() {
  Future<Uri> requestFor(String query) async {
    late Uri requested;
    final service = PlaceSearchService(
      accessToken: 'pk.test',
      client: MockClient((request) async {
        requested = request.url;
        return http.Response('{"features":[]}', 200);
      }),
    );
    await service.search(query);
    return requested;
  }

  test('escapes characters that would change the request', () async {
    final slash = await requestFor('12 1/2 Main St?#');
    expect(slash.pathSegments.last, '12 1/2 Main St?#.json');
    expect(slash.pathSegments, hasLength(4));
    expect(slash.queryParameters, {'access_token': 'pk.test', 'limit': '5'});

    expect((await requestFor('Main St; Amherst')).path, isNot(contains(';')));
  });
}
