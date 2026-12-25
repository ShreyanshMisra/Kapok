import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Apps built with the iOS 27 SDK are stopped at launch without this, before
  // any Dart code runs. Build 1.0.0+6 shipped that way.
  test('Info.plist adopts the UIScene life cycle', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final scene = plist.split('<key>UIApplicationSceneManifest</key>');
    expect(scene, hasLength(2));
    expect(scene.last, contains('<string>FlutterSceneDelegate</string>'));
    expect(
      scene.last,
      matches(r'<key>UISceneStoryboardFile</key>\s*<string>Main</string>'),
    );
  });
}
