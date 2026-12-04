import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/photo.dart';

class PhotoPage {
  const PhotoPage(this.photos, this.hasMore);

  final List<Photo> photos;
  final bool hasMore;
}

class PexelsApi {
  static const _apiKey = String.fromEnvironment('PEXELS_API_KEY');

  Future<PhotoPage> fetch({String query = '', int page = 1}) async {
    if (_apiKey.isEmpty) {
      throw const PhotoRequestException(
        'Add a Pexels API key to app-config.json and restart.',
      );
    }

    final uri = Uri.https(
      'api.pexels.com',
      query.isEmpty ? '/v1/curated' : '/v1/search',
      {'page': '$page', 'per_page': '24', if (query.isNotEmpty) 'query': query},
    );
    try {
      final response = await http
          .get(uri, headers: {'Authorization': _apiKey})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const PhotoRequestException(
          'Pexels rejected the API key. Check your app configuration.',
        );
      }
      if (response.statusCode == 429) {
        throw const PhotoRequestException(
          'Pexels request limit reached. Try again later.',
        );
      }
      if (response.statusCode != 200) {
        throw const PhotoRequestException(
          'Pexels could not load photos. Try again.',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final photos = (json['photos'] as List)
          .map((item) => Photo.fromJson(item as Map<String, dynamic>))
          .toList();
      return PhotoPage(photos, json['next_page'] != null);
    } on TimeoutException {
      throw const PhotoRequestException(
        'The request timed out. Check your connection and retry.',
      );
    } on http.ClientException {
      throw const PhotoRequestException(
        'Check your internet connection and retry.',
      );
    } on FormatException {
      throw const PhotoRequestException(
        'Pexels returned an unreadable response.',
      );
    } on TypeError {
      throw const PhotoRequestException(
        'Pexels returned unexpected photo data.',
      );
    }
  }
}

class PhotoRequestException implements Exception {
  const PhotoRequestException(this.message);
  final String message;
}
