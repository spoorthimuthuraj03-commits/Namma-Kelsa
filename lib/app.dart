/// Root application widget for Namma-Kelsa.
///
/// Wires up [MaterialApp.router] with the GoRouter, app theme, and the
/// [_AppLifecycleObserver] that pauses / resumes Supabase Realtime
/// subscriptions as the app moves to the background and foreground.
///
/// Requirements: 1.8, 9.5, 9.6
library app;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'providers/realtime_provider.dart';
import 'providers/search_provider.dart';
import 'providers/booking_provider.dart';
import 'core/demo_mode.dart';
import 'router/app_router.dart';

class NammaKelsaApp extends ConsumerStatefulWidget {
  const NammaKelsaApp({super.key});

  @override
  ConsumerState<NammaKelsaApp> createState() => _NammaKelsaAppState();
}

class _NammaKelsaAppState extends ConsumerState<NammaKelsaApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pauses all Realtime subscriptions when the app goes to the background,
  /// and resumes + re-syncs them when it returns to the foreground (Req 9.5, 9.6).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final realtime = ref.read(realtimeServiceProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      realtime.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      realtime.resumeAll();
      // Re-sync stale data that may have changed while backgrounded.
      ref.invalidate(searchResultsProvider);
      ref.invalidate(workerBookingsProvider(kDemoWorkerId));
      ref.invalidate(customerBookingsProvider(kDemoCustomerId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Namma Kelsa',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      routerConfig: router,
    );
  }

  ThemeData _buildTheme() {
    // Cyber Yellow & Black Premium Dark Theme
    const seedColor = Color(0xFFFFB300); // Rich Amber-Gold
    const primaryYellow = Color(0xFFFFD000);
    const deepBlack = Color(0xFF080A0F);
    const cardBlack = Color(0xFF0F1117);
    const surfaceBlack = Color(0xFF13161E);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primaryYellow,
      onPrimary: deepBlack,
      secondary: const Color(0xFFFFAB00),
      onSecondary: deepBlack,
      tertiary: const Color(0xFFFF8F00),
      surface: surfaceBlack,
      onSurface: const Color(0xFFF5F0E0),
      surfaceContainerHighest: cardBlack,
      outline: const Color(0xFF4A4030),
      outlineVariant: const Color(0xFF2A2418),
      primaryContainer: const Color(0xFF2A2000),
      onPrimaryContainer: primaryYellow,
      error: const Color(0xFFFF5252),
    );

    final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: deepBlack,
      textTheme: baseTextTheme.copyWith(
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(color: const Color(0xFFF5F0E0)),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(color: const Color(0xFFF5F0E0)),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(color: const Color(0xFFF5F0E0)),
        titleLarge: baseTextTheme.titleLarge?.copyWith(color: const Color(0xFFF5F0E0)),
        titleMedium: baseTextTheme.titleMedium?.copyWith(color: const Color(0xFFF5F0E0)),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: const Color(0xFFDDD8C4)),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: const Color(0xFFBBB5A0)),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFF5F0E0),
        titleTextStyle: GoogleFonts.inter(
          color: const Color(0xFFF5F0E0),
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF5F0E0)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryYellow,
          foregroundColor: deepBlack,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryYellow,
          side: const BorderSide(color: Color(0xFFFFD000), width: 1.5),
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF16191F),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2A2418)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2A2418)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFFD000), width: 1.5),
        ),
        labelStyle: const TextStyle(color: Color(0xFF888070)),
        floatingLabelStyle: const TextStyle(color: Color(0xFFFFD000), fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(color: Color(0xFF555040)),
        prefixIconColor: const Color(0xFF888070),
        suffixIconColor: const Color(0xFF888070),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBlack,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF2A2418)),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF1A1C24),
        selectedColor: const Color(0xFF2A2000),
        side: const BorderSide(color: Color(0xFF2A2418)),
        labelStyle: const TextStyle(color: Color(0xFFDDD8C4), fontSize: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: primaryYellow.withValues(alpha: 0.15),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFFFFD000));
          }
          return const IconThemeData(color: Color(0xFF888070));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(color: Color(0xFFFFD000), fontWeight: FontWeight.w700, fontSize: 11);
          }
          return const TextStyle(color: Color(0xFF888070), fontSize: 11);
        }),
      ),
    );
  }
}
