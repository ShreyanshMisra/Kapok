import 'package:flutter/material.dart';

/// Shows a resolved [name] prominently with the raw [id] as muted secondary
/// text. Falls back to the ID alone while the name is unknown.
class NameWithId extends StatelessWidget {
  final String? name;
  final String id;

  const NameWithId({super.key, required this.name, required this.id});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final idStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
      fontFamily: 'monospace',
      fontSize: 10,
    );
    final hasName = name != null && name!.isNotEmpty && name != id;
    return Text.rich(
      TextSpan(
        children: [
          if (hasName) ...[
            TextSpan(
              text: name,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.87),
                fontWeight: FontWeight.w600,
              ),
            ),
            const TextSpan(text: '  '),
          ],
          TextSpan(text: id, style: idStyle),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
