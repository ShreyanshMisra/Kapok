import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/task_model.dart';
import '../../map/models/map_controller.dart';
import '../../map/widgets/mapbox_map_view.dart';

/// Map centered on one task, with a pin at its location.
class TaskLocationMap extends StatefulWidget {
  const TaskLocationMap({super.key, required this.task});

  final TaskModel task;

  @override
  State<TaskLocationMap> createState() => _TaskLocationMapState();
}

class _TaskLocationMapState extends State<TaskLocationMap> {
  MapController? _map;
  Offset? _pin;

  void _updatePin() => setState(
    () => _pin = _map?.projectToScreen(
      widget.task.latitude,
      widget.task.longitude,
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: MapboxMapView(
          initialLatitude: widget.task.latitude,
          initialLongitude: widget.task.longitude,
          tasks: [widget.task],
          onMapReady: (controller) {
            _map = controller;
            _updatePin();
          },
          onCameraIdle: (_) => _updatePin(),
        ),
      ),
      if (_pin case final pin?)
        Positioned.fill(
          child: IgnorePointer(child: CustomPaint(painter: _PinPainter(pin))),
        ),
    ],
  );
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.position);

  final Offset position;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawCircle(
        position + const Offset(2, 2),
        8,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawCircle(position, 12, Paint()..color = AppColors.primary)
      ..drawCircle(
        position,
        12,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(position, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) =>
      oldDelegate.position != position;
}
