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
  late VideoPlayerController _controller;

  String _getVideoPath() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return 'assets/video/1.mp4';
    if (hour >= 12 && hour < 15) return 'assets/video/2.mp4';
    if (hour >= 15 && hour < 18) return 'assets/video/3.mp4';
    if (hour >= 18 && hour < 21) return 'assets/video/4.mp4';
    return 'assets/video/5.mp4';
  }

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(_getVideoPath())
      ..initialize().then((_) {
        if (mounted) setState(() {});
      });
    _controller.setVolume(0.0);
    _controller.setLooping(true);
    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    final title = 'home.hero_title'.tr();

    return Container(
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
                // 1. Video Background
                if (_controller.value.isInitialized)
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: _controller.value.size.width,
                        height: _controller.value.size.height,
                        child: VideoPlayer(_controller),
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
        .fadeIn();
  }
}
