class Photo {
  const Photo({
    required this.id,
    required this.width,
    required this.height,
    required this.photographer,
    required this.pageUrl,
    required this.thumbnailUrl,
    required this.imageUrl,
    required this.alt,
  });

  factory Photo.fromJson(Map<String, dynamic> json) {
    final sources = json['src'] as Map<String, dynamic>;
    return Photo(
      id: json['id'] as int,
      width: json['width'] as int,
      height: json['height'] as int,
      photographer: json['photographer'] as String,
      pageUrl: json['url'] as String,
      thumbnailUrl: sources['medium'] as String,
      imageUrl: sources['large'] as String,
      alt: json['alt'] as String? ?? '',
    );
  }

  final int id;
  final int width;
  final int height;
  final String photographer;
  final String pageUrl;
  final String thumbnailUrl;
  final String imageUrl;
  final String alt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'width': width,
    'height': height,
    'photographer': photographer,
    'url': pageUrl,
    'alt': alt,
    'src': {'medium': thumbnailUrl, 'large': imageUrl},
  };
}
