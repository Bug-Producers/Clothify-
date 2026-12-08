import 'dart:developer' as developer;
import 'dart:ui';

import 'package:clothify/app.dart';
import 'package:clothify/core/config/supabase_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    developer.log(
      details.exceptionAsString(),
      name: 'Clothify.FlutterError',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log(
      'Unhandled platform error',
      name: 'Clothify.PlatformError',
      error: error,
      stackTrace: stack,
    );
    return true;
  };

  if (SupabaseConfig.requireSupabase && !SupabaseConfig.isConfigured) {
    throw StateError(
      'REQUIRE_SUPABASE=true is set, but SUPABASE_URL or '
      'SUPABASE_PUBLISHABLE_KEY / SUPABASE_ANON_KEY is missing.',
    );
  }

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.apiKey,
    );
  } else {
    developer.log(
      'SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY not set — starting in Demo Mode.',
      name: 'Clothify.Bootstrap',
    );
  }

  runApp(
    const ProviderScope(
      child: ClothifyApp(),
    ),
  );
}
