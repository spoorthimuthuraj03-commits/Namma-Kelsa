import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../models/enums.dart';
import '../../../providers/search_provider.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  bool _loading = false;
  String? _loadingCategory;

  static const gold = Color(0xFFFFD000);
  static const deepBlack = Color(0xFF080A0F);

  Future<void> _searchFor(SkillCategory skill) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _loadingCategory = skill.name;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    try {
      ref.read(searchParamsNotifierProvider.notifier).update(
            SearchParams(
              skill: skill,
              latitude: 12.9716,
              longitude: 77.5946,
            ),
          );
      if (mounted) context.push('/customer/search/results');
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingCategory = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Find a Worker',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Booking History',
            onPressed: () => context.go('/customer/bookings'),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Hero Banner ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: GyroTiltCard(
                  borderRadius: 24,
                  maxTiltDeg: 8,
                  glowColor: gold,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              gold.withValues(alpha: 0.15),
                              const Color(0xFF1A1200).withValues(alpha: 0.9),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: gold.withValues(alpha: 0.25)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.my_location_rounded,
                                  color: gold, size: 22),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Find skilled workers near you',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: const Color(0xFFF5F0E0),
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap any category below to instantly find vetted workers within 50 km.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFFAA9A70),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Section Title ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Select a Service',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Category Grid ─────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final data = _categories[index];
                    final isBusy =
                        _loading && _loadingCategory == data.category.name;

                    return AnimatedScale(
                      scale: isBusy ? 0.97 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: GyroTiltCard(
                        borderRadius: 20,
                        maxTiltDeg: 13,
                        glowColor: gold,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isBusy
                                  ? gold
                                  : gold.withValues(alpha: 0.18),
                              width: isBusy ? 2 : 1,
                            ),
                            boxShadow: isBusy
                                ? [
                                    BoxShadow(
                                      color: gold.withValues(alpha: 0.20),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ]
                                : [],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                // Background image
                                Positioned.fill(
                                  child: Image.network(
                                    data.imageUrl,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, progress) {
                                      if (progress == null) return child;
                                      return Container(
                                        color: const Color(0xFF0F1117),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Color(0xFFFFD000),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Dark vignette
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          deepBlack.withValues(alpha: 0.85),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                  ),
                                ),

                                // Loading overlay
                                if (isBusy)
                                  Positioned.fill(
                                    child: Container(
                                      color:
                                          deepBlack.withValues(alpha: 0.5),
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: Color(0xFFFFD000),
                                          strokeWidth: 2.5,
                                        ),
                                      ),
                                    ),
                                  ),

                                // Frosted label
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: ClipRRect(
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 4, sigmaY: 4),
                                      child: Container(
                                        color: deepBlack
                                            .withValues(alpha: 0.55),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                          horizontal: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(data.icon,
                                                color: gold, size: 16),
                                            const SizedBox(width: 7),
                                            Expanded(
                                              child: Text(
                                                data.label,
                                                style: const TextStyle(
                                                  color: Color(0xFFF5F0E0),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // Tap gesture
                                Positioned.fill(
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      splashColor:
                                          gold.withValues(alpha: 0.18),
                                      highlightColor:
                                          gold.withValues(alpha: 0.06),
                                      onTap: _loading
                                          ? null
                                          : () =>
                                              _searchFor(data.category),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _categories.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Category config ──────────────────────────────────────────────────────────
class _CategoryData {
  final SkillCategory category;
  final String label;
  final IconData icon;
  final String imageUrl;

  const _CategoryData({
    required this.category,
    required this.label,
    required this.icon,
    required this.imageUrl,
  });
}

final List<_CategoryData> _categories = const [
  _CategoryData(
    category: SkillCategory.plumber,
    label: 'Plumber',
    icon: Icons.plumbing_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1504328345606-18bbc8c9d7d1?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.electrician,
    label: 'Electrician',
    icon: Icons.bolt_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.carpenter,
    label: 'Carpenter',
    icon: Icons.handyman_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1581858726788-75bc0f6a952d?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.painter,
    label: 'Painter',
    icon: Icons.format_paint_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.cleaner,
    label: 'Cleaner',
    icon: Icons.cleaning_services_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1581578731548-c64695cc6952?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.mason,
    label: 'Mason',
    icon: Icons.construction_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.welder,
    label: 'Welder',
    icon: Icons.local_fire_department_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1504917595217-d4dc5ebe6122?q=80&w=300',
  ),
  _CategoryData(
    category: SkillCategory.gardener,
    label: 'Gardener',
    icon: Icons.yard_rounded,
    imageUrl:
        'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?q=80&w=300',
  ),
];
