import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:peksoft_radio/core/ads/ad_config.dart';
import 'package:peksoft_radio/core/ads/ad_policy.dart';
import 'package:peksoft_radio/core/ads/ad_service.dart';
import 'package:peksoft_radio/core/ads/admob_ad_service.dart';
import 'package:peksoft_radio/core/analytics/firebase_analytics_service.dart';
import 'package:peksoft_radio/core/database/app_database.dart';
import 'package:peksoft_radio/core/di/providers.dart';
import 'package:peksoft_radio/core/normalisation/genre_map.dart';
import 'package:peksoft_radio/core/routing/app_router.dart';
import 'package:peksoft_radio/core/theme/app_theme.dart';
import 'package:peksoft_radio/core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bounded LRU image cache for smooth scrolling and predictable RAM usage.
  PaintingBinding.instance.imageCache
    ..maximumSize = 250
    ..maximumSizeBytes = 64 * 1024 * 1024;

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization skipped (guest mode): $e');
  }

  final Future<AppDatabase> databaseFuture = AppDatabase.openDefault();
  final Future<GenreMap> genreMapFuture = _loadGenreMap();
  final AppDatabase database = await databaseFuture;
  final GenreMap genreMap = await genreMapFuture;
  final AdPolicy adPolicy = AdPolicy();
  final AdConfig adConfig = AdConfig.production();
  final AdMobAdService adService = AdMobAdService(
    config: adConfig,
    policy: adPolicy,
  );
  final FirebaseAnalyticsService analyticsService = FirebaseAnalyticsService();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    unawaited(
      analyticsService.recordError(
        details.exception,
        details.stack,
        reason: details.context?.toDescription(),
        fatal: true,
      ),
    );
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    unawaited(analyticsService.recordError(error, stack, fatal: true));
    return false;
  };

  runApp(
    PekSoftRadioApp(
      overrides: <Override>[
        appDatabaseProvider.overrideWithValue(database),
        genreMapProvider.overrideWithValue(genreMap),
        adPolicyProvider.overrideWithValue(adPolicy),
        adConfigProvider.overrideWithValue(adConfig),
        adServiceProvider.overrideWithValue(adService),
        analyticsServiceProvider.overrideWithValue(analyticsService),
      ],
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(
      adService
          .runConsentFlowIfRequired()
          .then((AdConsentStatus status) {
            final bool granted =
                status == AdConsentStatus.notRequired ||
                status == AdConsentStatus.obtained;
            return analyticsService.setConsentGranted(granted);
          })
          .catchError((Object e) {
            debugPrint('Ad consent flow skipped: $e');
          }),
    );
  });
}

Future<GenreMap> _loadGenreMap() async {
  for (final assetPath in const <String>[
    'assets/config/genre-map.json',
    '../../packages/shared/genre-map.json',
  ]) {
    try {
      final String raw = await rootBundle.loadString(assetPath);
      return GenreMap.fromJsonString(raw);
    } catch (_) {
      // Try next candidate path.
    }
  }
  return GenreMap(
    version: 1,
    maxGenresPerStation: 2,
    noiseTags: const <String>{},
    definitions: const <GenreDefinition>[],
  );
}

class PekSoftRadioApp extends StatelessWidget {
  const PekSoftRadioApp({super.key, this.overrides = const <Override>[]});

  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: overrides,
      child: _BillingPurchaseObserver(
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: appThemeController,
          builder: (context, themeMode, _) {
            return MaterialApp.router(
              title: 'PekSoft Radio Browser',
              debugShowCheckedModeBanner: false,
              themeMode: themeMode,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }
}

/// Keeps the Google Play Billing purchase stream active from app launch so
/// pending or deferred subscriptions are acknowledged and unlocked immediately.
class _BillingPurchaseObserver extends ConsumerStatefulWidget {
  const _BillingPurchaseObserver({required this.child});

  final Widget child;

  @override
  ConsumerState<_BillingPurchaseObserver> createState() =>
      _BillingPurchaseObserverState();
}

class _BillingPurchaseObserverState
    extends ConsumerState<_BillingPurchaseObserver> {
  StreamSubscription<dynamic>? _sub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _sub = ref.read(billingServiceProvider).purchaseUpdates.listen((_) {
          if (mounted) {
            ref.invalidate(featureGateProvider);
          }
        });
      } catch (e) {
        debugPrint('Billing stream observer skipped: $e');
      }
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
