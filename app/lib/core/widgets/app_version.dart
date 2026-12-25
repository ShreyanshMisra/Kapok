import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Shows the installed version and build, such as "1.0.0 (7)".
class AppVersion extends StatelessWidget {
  const AppVersion({super.key, this.label, this.style});

  /// Text in front of the version.
  final String? label;
  final TextStyle? style;

  static final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _info,
    builder: (context, snapshot) {
      final info = snapshot.data;
      return Text(
        [
          ?label,
          if (info != null) '${info.version} (${info.buildNumber})',
        ].join(' '),
        style: style,
      );
    },
  );
}
