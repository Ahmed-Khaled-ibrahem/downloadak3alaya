import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// An image from the internet that fills its space and stays sharp.
///
/// It is decoded at the size it has on this screen. Posters are often
/// 2000x3000, which is too much memory for a page full of them.
class PosterImage extends StatelessWidget {
  const PosterImage(
    this.url, {
    super.key,
    this.error = const Center(child: Icon(Icons.movie, size: 50)),
  });

  final String url;

  /// Shown when the image cannot be loaded.
  final Widget error;

  @override
  Widget build(BuildContext context) {
    final density = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = _pixels(constraints.maxWidth * density);
        final height = _pixels(constraints.maxHeight * density);
        return Image(
          // Another image starts from the loading icon, but another size keeps
          // the old one until the new one is ready.
          key: ValueKey(url),
          gaplessPlayback: true,
          image: CoverImage(
            NetworkImage(posterUrl(url, width: width, height: height)),
            width: width,
            height: height,
          ),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          excludeFromSemantics: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
              wasSynchronouslyLoaded || frame != null
              ? child
              : const SizedBox.expand(child: Center(child: LoadingIcon())),
          errorBuilder: (_, _, _) => error,
        );
      },
    );
  }

  /// In steps, so that resizing the window does not decode at every pixel.
  static int _pixels(double size) => (size / 32).ceil() * 32;
}

/// The address of the smallest version of [url] that still looks sharp in a
/// space of [width] x [height] pixels.
///
/// Only TMDB, where most posters come from, has smaller versions. An original
/// can be ten times larger than what a card needs.
String posterUrl(String url, {required int width, required int height}) {
  const original = 'https://image.tmdb.org/t/p/original/';
  if (!url.startsWith(original)) return url;
  // The shape of the image is not known yet, so this expects a wide one
  // (16:9), which needs the most. Up to 25% too small is not visible.
  final needed = max(width, height * 16 / 9) * 0.75;
  for (final size in const [342, 500, 780, 1280]) {
    if (size >= needed) {
      return url.replaceFirst('/original/', '/w$size/');
    }
  }
  return url;
}

/// Decodes [image] just large enough to cover [width] x [height] pixels, and
/// never larger than it is.
///
/// `cacheWidth` cannot do this: it sets one side without knowing the shape of
/// the image, so a wide image in a tall card becomes far too small.
@immutable
class CoverImage extends ImageProvider<CoverImage> {
  const CoverImage(this.image, {required this.width, required this.height});

  final NetworkImage image;
  final int width;
  final int height;

  /// The size to decode an image of [imageWidth] x [imageHeight] at.
  ui.TargetImageSize targetSize(int imageWidth, int imageHeight) {
    final scale = max(width / imageWidth, height / imageHeight);
    if (scale >= 1) return const ui.TargetImageSize();
    return ui.TargetImageSize(
      width: (imageWidth * scale).ceil(),
      height: (imageHeight * scale).ceil(),
    );
  }

  @override
  Future<CoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(CoverImage key, ImageDecoderCallback decode) {
    final completer = key.image.loadImage(
      key.image,
      (buffer, {getTargetSize}) =>
          decode(buffer, getTargetSize: key.targetSize),
    );
    // A failed image is tried again the next time it is shown.
    completer.addEphemeralErrorListener((_, _) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return completer;
  }

  @override
  bool operator ==(Object other) =>
      other is CoverImage &&
      other.image == image &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(image, width, height);
}
