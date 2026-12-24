import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/place_search_service.dart';
import '../../../core/utils/logger.dart';

/// Finds addresses and places as the user types.
class MapSearchBar extends StatefulWidget {
  const MapSearchBar({
    super.key,
    required this.search,
    required this.onSelected,
  });

  final Future<List<PlaceResult>> Function(String query) search;
  final ValueChanged<PlaceResult> onSelected;

  @override
  State<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<MapSearchBar> {
  static const _typingPause = Duration(milliseconds: 350);
  static const _minQueryLength = 3;

  final _controller = TextEditingController();
  Timer? _debounce;
  List<PlaceResult> _results = const [];
  bool _isSearching = false;

  /// Bumped by every change to the query, so late results for an older query
  /// are dropped.
  int _query = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _reset() {
    _debounce?.cancel();
    _query++;
    setState(() {
      _results = const [];
      _isSearching = false;
    });
  }

  void _onTextChanged(String text) {
    _reset();
    if (text.trim().length < _minQueryLength) return;
    _debounce = Timer(_typingPause, () => _search(text));
  }

  Future<void> _search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;
    _debounce?.cancel();
    final id = ++_query;
    setState(() => _isSearching = true);
    var results = const <PlaceResult>[];
    try {
      results = await widget.search(query);
    } catch (e) {
      Logger.map('Place search failed', error: e);
    }
    if (!mounted || id != _query) return;
    setState(() {
      _results = results;
      _isSearching = false;
    });
  }

  void _select(PlaceResult place) {
    _reset();
    _controller.text = place.name;
    FocusScope.of(context).unfocus();
    widget.onSelected(place);
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          color: surface.withValues(alpha: 0.95),
          elevation: 4,
          shape: shape,
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).searchLocation,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        _reset();
                      },
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: _onTextChanged,
            onSubmitted: _search,
          ),
        ),
        if (_results.isNotEmpty)
          Card(
            color: surface,
            elevation: 4,
            margin: const EdgeInsets.only(top: 4),
            shape: shape,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _results.length,
                itemBuilder: (context, index) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on, size: 20),
                  title: Text(
                    _results[index].name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  onTap: () => _select(_results[index]),
                ),
              ),
            ),
          ),
        if (_isSearching)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
