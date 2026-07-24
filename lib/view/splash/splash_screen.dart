import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    // await Supabase.initialize(
    //   url: 'https://qnndatlqfaeudguiufuq.supabase.co',
    //   publishableKey: 'sb_publishable_72V6PYdoWemy4bNklg-qvg_ivA50Al4',
    // );
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      context.pushReplacementNamed('home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF280606), // deep dark purple
              Color(0xFF450808), // rich violet
              Color(0xFF731212), // deep purple
              Color(0xFFAD0D0D), // vivid purple
            ],
            stops: [0.0, 0.3, 0.65, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // ── background glow blobs ──
            Positioned(
              top: -80,
              left: -80,
              child: _GlowBlob(color: const Color(0xFFED3A3A), size: 320),
            ),
            Positioned(
              bottom: -100,
              right: -60,
              child: _GlowBlob(color: const Color(0xFFFB6B6B), size: 280),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: MediaQuery.of(context).size.width * 0.5,
              child: _GlowBlob(color: const Color(0xFFC62235), size: 200),
            ),

            // ── center content ──
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // outer glow ring
                  Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFFFB6B81).withOpacity(0.35),
                              const Color(0xFFED3A5B).withOpacity(0.15),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                        child: Center(
                          // glass circle
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFFFFFF), Color(0xFFF3E8FF)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFF62626,
                                  ).withOpacity(0.6),
                                  blurRadius: 50,
                                  spreadRadius: 8,
                                ),
                                BoxShadow(
                                  color: const Color(
                                    0xFFED3A5B,
                                  ).withOpacity(0.4),
                                  blurRadius: 80,
                                  spreadRadius: 20,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(42),
                              child: Image.asset('assets/images/logo.png'),
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(duration: 1200.ms, curve: Curves.easeOut)
                      .slideY(
                        begin: 0.3,
                        end: 0,
                        duration: 1400.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .scale(
                        begin: const Offset(0.85, 0.85),
                        end: const Offset(1, 1),
                        duration: 1500.ms,
                        curve: Curves.easeOutBack,
                      ),

                  const SizedBox(height: 36),

                  // app name / tagline (optional — remove if not needed)
                  Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFFE9D5FF), Color(0xFFFFFFFF)],
                            ).createShader(bounds),
                            child: Text(
                              'app.title'.tr(),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'app.tagline'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.45),
                              fontSize: 13,
                              letterSpacing: 2.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(
                        delay: 400.ms,
                        duration: 1300.ms,
                        curve: Curves.easeOut,
                      )
                      .slideY(
                        begin: 0.4,
                        end: 0,
                        delay: 400.ms,
                        duration: 1399.ms,
                        curve: Curves.easeOutCubic,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft blurred glow blob for background atmosphere
class _GlowBlob extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: size * 0.8,
            spreadRadius: size * 0.2,
          ),
        ],
      ),
    );
  }
}
