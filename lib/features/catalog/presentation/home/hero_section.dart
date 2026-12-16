import 'package:downloadak3alaya/core/widgets/on_screen.dart';
import 'package:downloadak3alaya/features/catalog/presentation/open_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class HeroSection extends ConsumerStatefulWidget {
  const HeroSection({super.key});

  @override
  HeroSectionState createState() => HeroSectionState();
}

class HeroSectionState extends ConsumerState<HeroSection> {
  /// Null when only the poster is shown.
  VideoPlayerController? _controller;
  bool _isOnScreen = true;

  /// Another clip for each part of the day.
  late final String _clip = switch (DateTime.now().hour) {
    >= 6 && < 12 => 'assets/video/1',
    >= 12 && < 15 => 'assets/video/2',
    >= 15 && < 18 => 'assets/video/3',
    >= 18 && < 21 => 'assets/video/4',
    _ => 'assets/video/5',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Phones are often on mobile data, so they do not download the video.
    final wantsVideo =
        MediaQuery.sizeOf(context).width >= 700 &&
        !MediaQuery.disableAnimationsOf(context);
    if (wantsVideo && _controller == null) _startVideo();
  }

  Future<void> _startVideo() async {
    final controller = _controller = VideoPlayerController.asset('$_clip.mp4');
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted) return;
      if (_isOnScreen) await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      // The poster stays.
      debugPrint('The hero video cannot be played: $error');
    }
  }

  void _setOnScreen(bool isOnScreen) {
    if (isOnScreen == _isOnScreen) return;
    _isOnScreen = isOnScreen;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    isOnScreen ? controller.play() : controller.pause();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    final title = 'home.hero_title'.tr();
    final controller = _controller;

    return OnScreen(
      onChanged: _setOnScreen,
      builder: (context, _) =>
          Container(
                height: isMobile ? 400 : 600,
                width: double.infinity,
                margin: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 64,
                  vertical: 24,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.black,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      // 1. The first frame of the video, then the video itself
                      Positioned.fill(
                        child: Image.asset(
                          '$_clip.webp',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                      ),
                      if (controller != null && controller.value.isInitialized)
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: controller.value.size.width,
                              height: controller.value.size.height,
                              child: VideoPlayer(controller),
                            ),
                          ),
                        ),

                      // 2. Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomRight,
                            end: Alignment.topLeft,
                            colors: [
                              Colors.black.withValues(alpha: 0.9),
                              Colors.black.withValues(alpha: 0.4),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),

                      // 3. Content
                      Padding(
                        padding: EdgeInsets.all(isMobile ? 24 : 64),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                  title,
                                  style: GoogleFonts.cairoPlay(
                                    fontSize: isMobile ? 32 : 56,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1,
                                    color: Colors.white,
                                  ),
                                )
                                .animate()
                                .moveY(
                                  begin: 30,
                                  end: 0,
                                  duration: const Duration(seconds: 1),
                                )
                                .fadeIn(),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    openSearch(context, ref);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 20,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'home.search'.tr(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .animate()
              .moveY(begin: 30, end: 0, duration: const Duration(seconds: 1))
              .fadeIn(),
    );
  }
}
