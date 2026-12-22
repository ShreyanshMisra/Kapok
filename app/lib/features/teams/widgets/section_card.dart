import 'package:flutter/material.dart';

/// Card with an icon and title above its content.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// What a section shows when it has no items: loading, an error or a note.
class SectionPlaceholder extends StatelessWidget {
  const SectionPlaceholder.loading({super.key}) : text = null, color = null;

  const SectionPlaceholder.text(String this.text, {super.key, this.color});

  final String? text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = this.text;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: text == null
          ? const Center(child: CircularProgressIndicator())
          : Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color:
                    color ?? theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
    );
  }
}
