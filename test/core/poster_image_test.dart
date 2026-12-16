import 'package:downloadak3alaya/core/widgets/poster_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A card of 190x230 on a screen with 2 pixels per point.
  const card = CoverImage(NetworkImage('x'), width: 380, height: 460);

  test('posters are decoded large enough to fill the card', () {
    // A tall and a wide image, and one that is nearly square.
    for (final (width, height) in [(2000, 3000), (1920, 1080), (1123, 1280)]) {
      final size = card.targetSize(width, height);
      expect(size.width, greaterThanOrEqualTo(380));
      expect(size.height, greaterThanOrEqualTo(460));
      expect(size.width, lessThan(width));
      expect(size.width! / size.height!, closeTo(width / height, 0.01));
    }
  });

  test('a small poster is not enlarged', () {
    final size = card.targetSize(300, 450);
    expect(size.width, isNull);
    expect(size.height, isNull);
  });

  test('TMDB posters are downloaded at the size the card needs', () {
    const url = 'https://image.tmdb.org/t/p/original/a.jpg';
    String version(int width, int height) =>
        posterUrl(url, width: width, height: height).split('/')[5];

    expect(version(192, 192), 'w342');
    expect(version(352, 384), 'w780');
    expect(version(1600, 800), 'w1280');
    expect(version(4000, 2000), 'original');
  });

  test('images from other sites keep their address', () {
    const url = 'https://res.cloudinary.com/x/image/upload/a.jpg';
    expect(posterUrl(url, width: 192, height: 192), url);
  });
}
