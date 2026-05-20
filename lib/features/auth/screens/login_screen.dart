import 'dart:async';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/floating_orbs_background.dart';
import '../../../core/widgets/gyro_tilt_card.dart';
import '../widgets/auth_form_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'demo@namma.com');
  final _passwordCtrl = TextEditingController(text: 'demo1234');

  late final AnimationController _entryCtrl;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;

  late final AnimationController _glowCtrl;
  late final Animation<double> _glowAnim;

  static const gold = Color(0xFFFFD000);
  static const deepBlack = Color(0xFF080A0F);

  @override
  void initState() {
    super.initState();

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoFade = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );
    _logoSlide = Tween<Offset>(begin: const Offset(0, -0.4), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    ));

    _cardFade = CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
      parent: _entryCtrl,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
    ));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _glowAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOutSine),
    );

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _entryCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: deepBlack,
      body: Stack(
        children: [
          // ── Drifting Gold Orbs ────────────────────────────────────────────
          const FloatingOrbsBackground(),

          // ── Scrollable Content ─────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    const SizedBox(height: 28),

                    // ── Animated Logo & Title ─────────────────────────────────
                    FadeTransition(
                      opacity: _logoFade,
                      child: SlideTransition(
                        position: _logoSlide,
                        child: AnimatedBuilder(
                          animation: _glowAnim,
                          builder: (context, _) => Column(
                            children: [
                              // Glowing icon
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  color: gold.withValues(alpha: 0.10),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: gold.withValues(alpha: _glowAnim.value * 0.7),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: gold.withValues(alpha: _glowAnim.value * 0.4),
                                      blurRadius: 28 * _glowAnim.value,
                                      spreadRadius: 4 * _glowAnim.value,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.construction_rounded,
                                    size: 36, color: gold),
                              ),
                              const SizedBox(height: 16),

                              // Shimmer title text
                              ShaderMask(
                                shaderCallback: (bounds) => LinearGradient(
                                  colors: [
                                    gold.withValues(alpha: _glowAnim.value),
                                    Colors.white,
                                    gold.withValues(alpha: _glowAnim.value * 0.8),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ).createShader(bounds),
                                child: Text(
                                  'NAMMA KELSA',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4,
                                    fontSize: 28,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Your trusted local workers marketplace',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF888070),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Showcase Carousel ─────────────────────────────────────
                    FadeTransition(
                      opacity: _logoFade,
                      child: const SizedBox(
                        height: 220,
                        child: ShowcaseCarousel(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── 3D Gyro-Tilt Frosted Credentials Card ─────────────────
                    FadeTransition(
                      opacity: _cardFade,
                      child: SlideTransition(
                        position: _cardSlide,
                        child: GyroTiltCard(
                          borderRadius: 28,
                          maxTiltDeg: 12,
                          glowColor: gold,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F1117).withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: gold.withValues(alpha: 0.22),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: gold.withValues(alpha: 0.06),
                                      blurRadius: 30,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Welcome Back',
                                        style: theme.textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -0.5,
                                          color: const Color(0xFFF5F0E0),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Sign in to explore your local marketplace',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: const Color(0xFF888070),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      AuthFormField(
                                        label: 'Email',
                                        controller: _emailCtrl,
                                        keyboardType: TextInputType.emailAddress,
                                        validator: (v) => (v == null || v.isEmpty)
                                            ? 'Email is required.'
                                            : null,
                                      ),
                                      const SizedBox(height: 12),
                                      AuthFormField(
                                        label: 'Password',
                                        controller: _passwordCtrl,
                                        isPassword: true,
                                        validator: (v) => (v == null || v.isEmpty)
                                            ? 'Password is required.'
                                            : null,
                                      ),
                                      const SizedBox(height: 24),
                                      // Worker Button
                                      ElevatedButton(
                                        onPressed: () => context.go('/worker/home'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: gold,
                                          foregroundColor: deepBlack,
                                          padding: const EdgeInsets.symmetric(vertical: 15),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.construction_rounded, size: 20),
                                            SizedBox(width: 8),
                                            Text('Enter as Worker',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w800, fontSize: 15)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      // Customer Button
                                      OutlinedButton(
                                        onPressed: () => context.go('/customer/search'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: gold,
                                          side: BorderSide(
                                              color: gold.withValues(alpha: 0.5), width: 1.5),
                                          padding: const EdgeInsets.symmetric(vertical: 15),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.person_search_rounded, size: 20),
                                            SizedBox(width: 8),
                                            Text('Enter as Customer',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w700, fontSize: 15)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Don't have an account? ",
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              color: const Color(0xFF666050),
                                            ),
                                          ),
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize.shrinkWrap,
                                              foregroundColor: gold,
                                            ),
                                            onPressed: () => context.push('/register'),
                                            child: const Text('Register',
                                                style: TextStyle(fontWeight: FontWeight.w700)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ── PREMIUM SHOWCASE CAROUSEL ────────────────────────────────────────────────
class ShowcaseCarousel extends StatefulWidget {
  const ShowcaseCarousel({super.key});

  @override
  State<ShowcaseCarousel> createState() => _ShowcaseCarouselState();
}

class _ShowcaseCarouselState extends State<ShowcaseCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, String>> _slides = [
    {
      'image': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?q=80&w=600',
      'title': 'Certified Electricians',
      'subtitle': 'Safe wiring and appliance repairs at your doorstep',
    },
    {
      'image': 'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?q=80&w=600',
      'title': 'Expert Plumbers',
      'subtitle': 'Quick leak fixes and premium plumbing setups',
    },
    {
      'image': 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?q=80&w=600',
      'title': 'Professional Painters',
      'subtitle': 'Transform your spaces with rich, vibrant finishes',
    },
    {
      'image': 'https://images.unsplash.com/photo-1581858726788-75bc0f6a952d?q=80&w=600',
      'title': 'Skilled Carpenters',
      'subtitle': 'Custom wooden furniture crafting and installations',
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        final nextPage = (_currentPage + 1) % _slides.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFD000);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemCount: _slides.length,
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return GyroTiltCard(
                borderRadius: 24,
                maxTiltDeg: 8,
                glowColor: gold,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: gold.withValues(alpha: 0.18)),
                    boxShadow: [
                      BoxShadow(
                        color: gold.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            slide['image']!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: const Color(0xFF0F1117),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFFFFD000), strokeWidth: 2),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.75),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0, right: 0, bottom: 0,
                          child: Container(height: 2, color: gold.withValues(alpha: 0.6)),
                        ),
                        Positioned(
                          left: 16, right: 16, bottom: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(slide['title']!,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17)),
                              const SizedBox(height: 3),
                              Text(slide['subtitle']!,
                                  style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.70),
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = index == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 5,
              width: isActive ? 20 : 5,
              decoration: BoxDecoration(
                color: isActive ? gold : gold.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}
