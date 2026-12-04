import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/photo.dart';
import '../state/preferences.dart';
import '../widgets/photo_grid.dart';

Route<dynamic>? photoRoute(RouteSettings settings) {
  final arguments = settings.arguments;
  if (settings.name != '/photo' ||
      arguments is! ({Photo photo, SavedPhotos saved})) {
    return null;
  }
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (context) =>
        PhotoDetailScreen(photo: arguments.photo, saved: arguments.saved),
  );
}

class PhotoDetailScreen extends StatelessWidget {
  const PhotoDetailScreen({
    super.key,
    required this.photo,
    required this.saved,
  });

  final Photo photo;
  final SavedPhotos saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo detail'),
        actions: [
          SaveButton(photo: photo, saved: saved),
          Builder(
            builder: (buttonContext) => IconButton(
              tooltip: 'Share photo',
              icon: const Icon(Icons.share_outlined),
              onPressed: () async {
                final box = buttonContext.findRenderObject() as RenderBox;
                try {
                  await SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Photo by ${photo.photographer} on Pexels\n${photo.pageUrl}',
                      sharePositionOrigin:
                          box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                } catch (_) {
                  if (buttonContext.mounted) {
                    ScaffoldMessenger.of(buttonContext).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open the share sheet.'),
                      ),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: photo.width > 0 && photo.height > 0
                    ? photo.width / photo.height
                    : 1,
                child: Semantics(
                  image: true,
                  label: photo.alt.isEmpty
                      ? 'Photo by ${photo.photographer}'
                      : photo.alt,
                  child: PhotoImage(url: photo.imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(photo.photographer, style: theme.textTheme.titleLarge),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () async {
                  if (!await launchUrl(
                        Uri.parse(photo.pageUrl),
                        mode: LaunchMode.externalApplication,
                      ) &&
                      context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open the photo on Pexels.'),
                      ),
                    );
                  }
                },
                child: const Text('View on Pexels'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
