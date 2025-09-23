import 'package:flutter/material.dart';
import 'package:luwas_travel_app/components/home_screen.dart';

class HomeSection extends StatefulWidget {
  const HomeSection({super.key});

  @override
  State<HomeSection> createState() => _HomeSectionState();
}

class _HomeSectionState extends State<HomeSection> with TickerProviderStateMixin {
  late AnimationController _textController;
  late AnimationController _buttonController;
  late AnimationController _bgController;

  late Animation<Offset> _titleSlide;
  late Animation<Offset> _subtitleSlide;
  late Animation<double> _buttonScale;
  late Animation<Color?> _gradientAnim;

  @override
  void initState() {
    super.initState();

    // Text animations
    _textController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _titleSlide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );
    _subtitleSlide = Tween<Offset>(begin: const Offset(0, 2), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );
    _textController.forward();

    // Button animation (scale bounce)
    _buttonController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _buttonScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.elasticOut),
    );
    _buttonController.forward();

    // Animated gradient overlay
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);
    _gradientAnim = ColorTween(
      begin: Colors.black.withOpacity(0.6),
      end: Colors.black.withOpacity(0.3),
    ).animate(_bgController);
  }

  @override
  void dispose() {
    _textController.dispose();
    _buttonController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: _gradientAnim,
      builder: (context, child) {
        return Scaffold(
          body: Stack(
            children: [
              // Background Image with parallax effect
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.2, end: 1.0),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeOut,
                  builder: (_, value, __) {
                    return Transform.scale(
                      scale: value,
                      child: const Image(
                        image: AssetImage('assets/images/palawan.jpg'),
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
              ),

              // Gradient overlay (animated)
              Container(
                height: screenSize.height,
                width: screenSize.width,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_gradientAnim.value!, Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),

              // Text + Button
              Positioned(
                bottom: 60,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SlideTransition(
                      position: _titleSlide,
                      child: const Text(
                        "Discover Pre-Planned Adventures",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SlideTransition(
                      position: _subtitleSlide,
                      child: const Text(
                        "Explore curated travel experiences across the Philippines.",
                        style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ScaleTransition(
                      scale: _buttonScale,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0058B6),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) => const HomeScreen(),
                              transitionsBuilder: (_, animation, __, child) {
                                return FadeTransition(opacity: animation, child: child);
                              },
                              transitionDuration: const Duration(milliseconds: 800),
                            ),
                          );
                        },
                        child: const Text(
                          "Start Exploring",
                          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
