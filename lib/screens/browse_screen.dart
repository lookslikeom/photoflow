import 'dart:async';

import 'package:flutter/material.dart';

import '../data/pexels_api.dart';
import '../models/photo.dart';
import '../state/preferences.dart';
import '../widgets/photo_grid.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key, required this.saved, this.search = false});

  final SavedPhotos saved;
  final bool search;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final _api = PexelsApi();
  final _photos = <Photo>[];
  Timer? _debounce;
  String _query = '';
  String? _error;
  int _generation = 0;
  int _nextPage = 1;
  bool _hasMore = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (!widget.search) _fetch(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changeQuery(String input) {
    final query = input.trim();
    if (query == _query) return;
    _debounce?.cancel();
    _generation++;
    setState(() {
      _query = query;
      _photos.clear();
      _error = null;
      _hasMore = false;
      _loading = query.isNotEmpty;
    });
    if (query.isNotEmpty) {
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => _fetch(reset: true),
      );
    }
  }

  Future<void> _fetch({bool reset = false}) async {
    if (!reset && (_loading || !_hasMore)) return;
    if (widget.search && _query.isEmpty) return;
    final generation = ++_generation;
    final page = reset ? 1 : _nextPage;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.fetch(query: _query, page: page);
      if (!mounted || generation != _generation) return;
      setState(() {
        if (reset) _photos.clear();
        final ids = _photos.map((photo) => photo.id).toSet();
        _photos.addAll(data.photos.where((photo) => ids.add(photo.id)));
        _nextPage = page + 1;
        _hasMore = data.hasMore && data.photos.isNotEmpty;
      });
    } on PhotoRequestException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error.message;
        if (reset) _hasMore = false;
      });
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _errorView({required bool reset}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_error!, textAlign: TextAlign.center),
        TextButton(
          onPressed: () => _fetch(reset: reset),
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _results() {
    if (_photos.isEmpty) {
      final Widget status;
      if (_loading) {
        status = const CircularProgressIndicator();
      } else if (_error != null) {
        status = _errorView(reset: true);
      } else if (widget.search && _query.isEmpty) {
        status = const Text('Search Pexels for photos.');
      } else {
        status = Text(
          widget.search ? 'No photos match “$_query”.' : 'No photos available.',
        );
      }
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(padding: const EdgeInsets.all(24), child: status),
            ),
          ),
        ],
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (event) {
        if (event.depth == 0 &&
            event is ScrollUpdateNotification &&
            event.metrics.extentAfter < 500 &&
            _error == null) {
          _fetch();
        }
        return false;
      },
      child: PhotoGrid(
        photos: _photos,
        saved: widget.saved,
        footer: _error != null
            ? _errorView(reset: !_hasMore)
            : _loading
            ? const CircularProgressIndicator()
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.search)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: TextField(
              onChanged: _changeQuery,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search photos',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
        Expanded(
          child: widget.search
              ? _results()
              : RefreshIndicator(
                  onRefresh: () => _fetch(reset: true),
                  child: _results(),
                ),
        ),
      ],
    );
  }
}
