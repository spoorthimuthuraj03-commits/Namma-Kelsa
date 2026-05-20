import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/demo_mode.dart';

/// Background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase init (graceful — placeholder config in demo mode) ────────────
  try {
    await Firebase.initializeApp();
    if (!kDemoMode) {
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
    }
  } catch (e) {
    // Firebase not configured — safe to continue in demo mode
    debugPrint('Firebase init skipped: $e');
  }

  // ── Supabase init (graceful — empty URL in demo mode) ─────────────────────
  const supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  const supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  try {
    await Supabase.initialize(
      url: supabaseUrl.isEmpty ? 'https://placeholder.supabase.co' : supabaseUrl,
      anonKey: supabaseAnonKey.isEmpty
          ? 'placeholder-anon-key'
          : supabaseAnonKey,
    );
  } catch (e) {
    debugPrint('Supabase init skipped: $e');
  }

  runApp(
    const ProviderScope(
      child: NammaKelsaApp(),
    ),
  );
}
