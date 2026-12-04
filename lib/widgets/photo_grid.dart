import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../models/photo.dart';
import '../state/preferences.dart';

class PhotoGrid extends StatelessWidget {
  const PhotoGrid({
    super.key,
    required this.photos,
    required this.saved,
    this.footer,
  });

  final List<Photo> photos;
  final SavedPhotos saved;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.sizeOf(context).width >= 650 ? 3 : 2;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          sliver: SliverMasonryGrid.count(
            crossAxisCount: columns,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return _PhotoTile(
                key: ValueKey(photo.id),
                photo: photo,
                saved: saved,
              );
            },
          ),
        ),
        if (footer != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Center(child: footer),
            ),
          ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({super.key, required this.photo, required this.saved});

  final Photo photo;
  final SavedPhotos saved;

  @override
  Widget build(BuildContext context) {
    final ratio = photo.width > 0 && photo.height > 0
        ? photo.width / photo.height
        : 1.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 230),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: ratio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                button: true,
                label: photo.alt.isEmpty
                    ? 'Photo by ${photo.photographer}'
                    : photo.alt,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed(
                    '/photo',
                    arguments: (photo: photo, saved: saved),
                  ),
                  child: PhotoImage(url: photo.thumbnailUrl, fit: BoxFit.cover),
                ),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  shape: const CircleBorder(),
                  child: SaveButton(photo: photo, saved: saved),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.photo, required this.saved});

  final Photo photo;
  final SavedPhotos saved;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: saved,
      builder: (context, _) {
        final selected = saved.contains(photo.id);
        return IconButton(
          tooltip: selected ? 'Remove from saved' : 'Save photo',
          isSelected: selected,
          onPressed: () async {
            try {
              await saved.toggle(photo);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not update saved photos. Try again.'),
                  ),
                );
              }
            }
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              selected ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              key: ValueKey(selected),
              color: selected ? Theme.of(context).colorScheme.primary : null,
            ),
          ),
        );
      },
    );
  }
}

class PhotoImage extends StatelessWidget {
  const PhotoImage({super.key, required this.url, required this.fit});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Image.network(
        url,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => const Center(
          child: Icon(
            Icons.broken_image_outlined,
            semanticLabel: 'Photo unavailable',
          ),
        ),
      ),
    );
  }
}
