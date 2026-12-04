import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:peksoft_radio/core/ads/ad_service.dart';
import 'package:peksoft_radio/core/ads/admob_ad_service.dart';
import 'package:peksoft_radio/core/di/providers.dart';
import 'package:peksoft_radio/core/theme/app_theme.dart';
import 'package:peksoft_radio/core/theme/design_tokens.dart';
import 'package:peksoft_radio/core/widgets/ad_slot_placeholder.dart';

/// Live anchored adaptive Google AdMob banner slot.
///
/// - Automatically hides for PekSoft Plus subscribers (`!adsEnabled`).
/// - Loads a real `BannerAd` (`AdWidget`) once `AdMobAdService` finishes SDK
///   initialization, collapsing cleanly to zero height on no-fill.
/// - In widget/golden tests where `adServiceProvider` is overridden with a
///   test double, optionally renders [AdSlotPlaceholder] so existing UI tests
///   remain deterministic.
class AdMobBannerSlot extends ConsumerStatefulWidget {
  const AdMobBannerSlot({
    super.key,
    this.showPlaceholderInTests = true,
  });

  final bool showPlaceholderInTests;

  @override
  ConsumerState<AdMobBannerSlot> createState() => _AdMobBannerSlotState();
}

class _AdMobBannerSlotState extends ConsumerState<AdMobBannerSlot> {
  BannerAd? _bannerAd;
  AdSize? _loadedSize;
  bool _isLoaded = false;
  bool _isLoading = false;
  int _retryCount = 0;
  Timer? _retryTimer;
  AdService? _attachedService;

  bool get _isLivePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncServiceAndLoad();
  }

  void _syncServiceAndLoad() {
    final AdService service = ref.read(adServiceProvider);
    if (_attachedService != service) {
      _attachedService?.adsReadyListenable.removeListener(_onAdsReadyChanged);
      _attachedService = service;
      service.adsReadyListenable.addListener(_onAdsReadyChanged);
    }
    if (service is AdMobAdService &&
        _isLivePlatform &&
        service.adsReadyListenable.value) {
      unawaited(_loadBanner(service));
    }
  }

  void _onAdsReadyChanged() {
    if (!mounted) return;
    final AdService? service = _attachedService;
    if (service is AdMobAdService &&
        _isLivePlatform &&
        service.adsReadyListenable.value) {
      unawaited(_loadBanner(service));
    }
  }

  Future<void> _loadBanner(AdMobAdService service) async {
    if (_isLoaded || _isLoading) return;
    final String? unitId = service.config.bannerAdUnitId;
    if (unitId == null || unitId.isEmpty) return;

    _isLoading = true;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final int targetWidth = (screenWidth - (AppSpacing.lg * 2)).truncate().clamp(
      320,
      728,
    );

    AdSize size = AdSize.banner;
    try {
      final AnchoredAdaptiveBannerAdSize? adaptive =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
            targetWidth,
          );
      if (adaptive != null) {
        size = adaptive;
      }
    } catch (_) {
      // Fall back to standard 320x50 banner if adaptive sizing fails.
    }

    if (!mounted) {
      _isLoading = false;
      return;
    }

    final BannerAd ad = BannerAd(
      adUnitId: unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad loaded) {
          if (!mounted) {
            loaded.dispose();
            return;
          }
          _retryTimer?.cancel();
          _retryCount = 0;
          setState(() {
            _bannerAd = loaded as BannerAd;
            _loadedSize = size;
            _isLoaded = true;
            _isLoading = false;
          });
        },
        onAdFailedToLoad: (Ad failed, LoadAdError error) {
          debugPrint('AdMobBannerSlot failed to load: ${error.code} ${error.message}');
          failed.dispose();
          if (mounted) {
            setState(() {
              _isLoaded = false;
              _isLoading = false;
            });
            if (_retryCount < 1) {
              _retryCount += 1;
              _retryTimer?.cancel();
              _retryTimer = Timer(const Duration(seconds: 10), () {
                if (mounted) {
                  unawaited(_loadBanner(service));
                }
              });
            }
          }
        },
      ),
    );
    await ad.load();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _attachedService?.adsReadyListenable.removeListener(_onAdsReadyChanged);
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AdService service = ref.watch(adServiceProvider);
    final bool adsEnabled = ref
        .watch(featureGateProvider)
        .maybeWhen(data: (gate) => gate.adsEnabled, orElse: () => true);

    if (!adsEnabled) {
      return const SizedBox.shrink();
    }

    // Keep widget/golden tests deterministic when using FakeAdService.
    if (service is! AdMobAdService || !_isLivePlatform) {
      return widget.showPlaceholderInTests
          ? const AdSlotPlaceholder()
          : const SizedBox.shrink();
    }

    if (!_isLoaded || _bannerAd == null || _loadedSize == null) {
      return const SizedBox.shrink();
    }

    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Center(
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          width: _loadedSize!.width.toDouble(),
          height: _loadedSize!.height.toDouble(),
          child: AdWidget(ad: _bannerAd!),
        ),
      ),
    );
  }
}
