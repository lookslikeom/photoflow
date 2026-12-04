import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_asgn/app.dart';
import 'package:flutter_asgn/models/photo.dart';
import 'package:flutter_asgn/state/preferences.dart';

void main() {
  test(
    'Saved photos survive a reload and stay separate for each account',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      const photo = Photo(
        id: 7,
        width: 400,
        height: 600,
        photographer: 'Test photographer',
        pageUrl: 'https://www.pexels.com/photo/7/',
        thumbnailUrl: 'https://images.pexels.com/photos/7/thumb.jpg',
        imageUrl: 'https://images.pexels.com/photos/7/large.jpg',
        alt: '',
      );
      final first = SavedPhotos(preferences, 'first');
      await first.toggle(photo);
      first.dispose();

      await preferences.reload();
      final restored = SavedPhotos(preferences, 'first');
      final second = SavedPhotos(preferences, 'second');
      expect(restored.photos.single.id, photo.id);
      expect(second.photos, isEmpty);

      await restored.toggle(photo);
      expect(restored.photos, isEmpty);
      restored.dispose();
      second.dispose();
    },
  );

  testWidgets('PhotoFlow shows setup instructions after the splash', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(PhotoFlowApp(preferences: preferences));

    expect(find.text('PhotoFlow'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('PhotoFlow setup'), findsOneWidget);
  });
}
