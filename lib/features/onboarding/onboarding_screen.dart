import 'dart:io';
import 'package:shonenx/core/utils/device_info.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:flutter/foundation.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:collection/collection.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/home_layout_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/onboarding/onboarding_provider.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/source_engine/providers/inbuilt_sources_provider.dart';
import 'package:shonenx/shared/widgets/permission_sheet.dart';
import 'package:shonenx/shared/widgets/svg_icon.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/core/theme/standard_schemes.dart';
import 'package:shonenx/features/discovery/presentation/widgets/cards/media_card.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_card_layout.dart';
import 'package:shonenx/features/discord/presentation/discord_login_page.dart';
import 'package:shonenx/features/discord/presentation/widgets/discord_rpc_preview_card.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/extensions/presentation/widgets/runtime_setup_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/preset_gallery_sheet.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/privacy_policy_dialog.dart';

enum _CardTarget { browse, watching, reading }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int _selectedContentFocus = 2;
  _CardTarget _selectedCardTarget = _CardTarget.browse;
  bool _isAndroidTv = false;

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool _isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600;

  bool _shouldShowExperimentalUiStep(BuildContext context) =>
      _isDesktop || _isAndroidTv || _isTablet(context);

  @override
  void initState() {
    super.initState();
    _detectAndroidTv();
  }

  Future<void> _detectAndroidTv() async {
    final isTv = await DeviceInfo.isAndroidTv();
    if (mounted && isTv) {
      setState(() => _isAndroidTv = true);
    }
  }

  void _previousPage() {
    if (_pageController.hasClients && _currentIndex > 0) {
      _pageController.animateToPage(
        _currentIndex - 1,
        duration: const Duration(milliseconds: 450),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  void _nextPage() {
    if (_pageController.hasClients) {
      final totalPages = _stepsFor(context).length;
      final int targetPage =
          (_pageController.page?.round() ?? _currentIndex) + 1;

      if (targetPage < totalPages) {
        _pageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.fastOutSlowIn,
        );
      } else {
        _finishOnboarding();
      }
    }
  }

  Future<void> _finishOnboarding() async {
    if (!ref.read(privacyPolicyAcceptedProvider)) {
      await showPrivacyPolicyDialog(context, ref);
      if (!mounted || !ref.read(privacyPolicyAcceptedProvider)) return;
    }
    ref.read(onboardingProvider.notifier).completeOnboarding();
    if (mounted) {
      context.goHome();
    }
  }

  List<({String label, IconData icon})> _stepsFor(BuildContext context) =>
      const [
        (label: 'Welcome', icon: Icons.auto_awesome_rounded),
        (label: 'Discovery', icon: Icons.travel_explore_rounded),
        (label: 'Sync & Sources', icon: Icons.sync_rounded),
        (label: 'Cards', icon: Icons.style_outlined),
        (label: 'Navigation', icon: Icons.space_dashboard_outlined),
        (label: 'Appearance', icon: Icons.palette_outlined),
        (label: 'Integrations', icon: Icons.hub_outlined),
        (label: 'Ready', icon: Icons.check_circle_outline_rounded),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final steps = _stepsFor(context);
    final totalPages = steps.length;
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;

    final pageView = PageView(
      controller: _pageController,
      onPageChanged: (index) {
        setState(() => _currentIndex = index);
      },
      physics: const BouncingScrollPhysics(),
      children: [
        _buildWelcomePage(theme, cs),
        _buildDiscoveryGuidePage(theme, cs),
        _buildSyncAndSourcesPage(theme, cs),
        _buildCardStylePage(theme, cs),
        _buildShellLayoutPage(theme, cs),
        _buildThemePage(theme, cs),
        _buildIntegrationsPage(theme, cs),
        _buildReadyPage(theme, cs),
      ],
    );

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: isWideScreen
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 264,
                    child: _buildWideStepRail(theme, cs, steps),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: pageView),
                        _buildBottomControls(
                          theme,
                          cs,
                          totalPages,
                          isWideScreen,
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  _buildCompactTopBar(theme, cs, steps),
                  Expanded(child: pageView),
                  _buildBottomControls(theme, cs, totalPages, isWideScreen),
                ],
              ),
      ),
    );
  }

  Widget _buildWideStepRail(
    ThemeData theme,
    ColorScheme cs,
    List<({String label, IconData icon})> steps,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgIcon(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 344 621" width="344" height="621"><path d="M 159.2 515.84Q 166.12 520.83 167.49 521.49C 172.06 523.67 180.09 528.8 184.78 531.41Q 219.92 550.94 256.51 573.47A 1.26 1.25 -65 0 1 257.04 574.94C 255.87 578.46 254.22 582.5 252.75 585.21Q 244.45 600.59 237.19 614.43A 1.33 1.33 31.71 0 1 235.24 614.89C 227.06 608.94 218.45 604.55 210.01 599.29C 193.4 588.93 176.06 579.32 155.06 567.44Q 147.18 562.98 109.83 540.2C 97.04 532.4 86.29 526.57 73.9 519.4C 67.14 515.48 59.22 509.59 54.8 506.16Q 54.63 506.03 53.92 505.17A 0.91 0.91 67.15 0 1 54.52 503.69C 60.1 503.08 64.95 502.84 71.02 501.17Q 72.33 500.81 89.35 496.55Q 101.66 493.46 119.05 486.77Q 137.28 479.76 159.61 468.85Q 169.97 463.78 194.14 448.57Q 198.69 445.7 203.85 441.87C 219.98 429.89 235.19 416.97 246.26 404Q 250.1 399.5 260.39 386.16Q 280.24 360.41 289.24 329.69C 290.71 324.68 291.56 318.79 293.35 313.14A 0.5 0.49 88.01 0 0 292.7 312.53Q 290.93 313.24 289.53 314.32Q 275.18 325.41 259.57 331.8Q 253.98 334.09 246.22 336.73Q 239.58 339 232.5 340.59Q 212.63 345.05 192.01 345.14C 163.09 345.26 137.23 342.19 111.5 345.5Q 101.69 346.76 85.79 351.67C 80.44 353.33 73.16 356.98 69.08 359.11Q 63.45 362.04 54.21 367.96C 38.89 377.77 24.21 389.7 11.41 401.64A 0.81 0.8 -24.97 0 1 10.06 401.15Q 9.21 394.22 7.25 384.01C 5.72 376.06 5.82 365.35 5.83 356.96C 5.86 341.18 8.01 324.22 11.39 308.04Q 14.69 292.21 19.24 279.7C 22.19 271.57 25.72 262.08 29.61 254.31Q 32.87 247.81 35.45 242.42Q 39.76 233.38 50.97 216.26C 53.81 211.94 56.73 208.45 61.34 202.34Q 76.35 182.46 86.83 172.09Q 96.85 162.16 116.13 146.15Q 131.98 132.99 154.15 121.9Q 162.54 117.71 167.51 115.15Q 175.65 110.95 184.9 107.93A 0.32 0.32 54.25 0 0 184.99 107.37Q 182.33 105.39 178.73 103.35C 172.05 99.55 165.01 94.17 157.69 90.11Q 146.18 83.73 135.21 77.62Q 111.34 64.32 87.3 50.43Q 84.4 48.75 81.78 46.31A 0.63 0.62 -53.26 0 1 81.67 45.54Q 85.61 38.72 86.2 37.41Q 87.74 33.95 99.41 6.47A 1.75 1.74 27.99 0 1 101.97 5.69C 114.9 14.13 130.42 22.13 141.64 29.15C 151.11 35.08 168.97 44.59 182.1 52.6Q 190.98 58.01 199.78 62.68C 210.79 68.52 220.93 75.29 231.78 81.46Q 252.65 93.31 277 108.02Q 284.11 112.32 290.07 118.21A 0.91 0.91 47.25 0 1 290.02 119.55C 287.31 121.87 284.93 122.89 280.88 123.51Q 247.19 128.65 215.87 140.86Q 212.75 142.08 201.12 147.24C 181.62 155.89 163.5 166.89 146.05 179.81C 138.72 185.24 130.26 192.64 122.61 200.38C 114.38 208.71 105.26 217.66 97.8 227.79Q 83.36 247.43 73.61 265.09Q 64.38 281.83 59.62 297.32Q 54.45 314.15 54.24 315.49Q 53.81 318.24 53.72 319.52A 0.38 0.38 77.97 0 0 54.27 319.88Q 63.41 315.06 73.47 310.47Q 81.63 306.75 89.01 305.29Q 97.8 303.54 98.69 303.33Q 104.48 301.98 108.42 301.7C 113.46 301.34 123.39 299.54 130.57 299.45Q 149.37 299.21 168.51 300.3Q 184.06 301.19 199.89 300.28Q 217.38 299.27 230.8 295.3Q 255.83 287.87 275.41 273.42Q 297.99 256.74 317.97 233.19C 320.97 229.66 323.49 227 326.37 223.13Q 327.87 221.12 331.33 217.94A 0.78 0.78 40.63 0 1 332.29 217.87Q 333.59 218.76 334.03 220.38Q 337.96 234.72 338.76 240.26C 339.88 248.14 341.36 254.57 341.61 261.32Q 342.17 276.24 341.73 293.34Q 341.55 300.31 340.36 307.22Q 340.27 307.75 338.3 321.06Q 337.3 327.8 333.27 342.67Q 330.48 353.01 326 363.61Q 316.75 385.56 308.39 399.67Q 304.94 405.5 298.25 415.44Q 293.4 422.66 286.92 430.38Q 266.06 455.23 239.53 474.52Q 238.21 475.47 228.14 482.31C 214.59 491.51 200.62 498.95 184.69 505.92Q 176.14 509.67 169.38 511.59C 165.34 512.74 162.76 514.23 159.29 515.31A 0.3 0.3 -35.58 0 0 159.2 515.84Z" fill="#ff0000"/></svg>',
                size: 24,
                color: cs.primary,
              ),
              const SizedBox(width: 10),
              Text(
                'ShonenX',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: AppCardGroup(
                padding: EdgeInsets.zero,
                children: [
                  for (var index = 0; index < steps.length; index++)
                    AppCardSurface(
                      selected: _currentIndex == index,
                      selectedColor: cs.primaryContainer.withValues(
                        alpha: 0.78,
                      ),
                      enableHaptics: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      onTap: () {
                        if (_pageController.hasClients) {
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.fastOutSlowIn,
                          );
                        }
                      },
                      child: Row(
                        children: [
                          SizedBox(
                            width: 22,
                            child: Text(
                              (index + 1).toString().padLeft(2, '0'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: _currentIndex == index
                                    ? cs.onPrimaryContainer
                                    : index < _currentIndex
                                    ? cs.primary
                                    : cs.onSurfaceVariant.withValues(
                                        alpha: 0.55,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              steps[index].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: _currentIndex == index
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: _currentIndex == index
                                    ? cs.onPrimaryContainer
                                    : index < _currentIndex
                                    ? cs.onSurface.withValues(alpha: 0.8)
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (index < _currentIndex)
                            Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: cs.primary,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_currentIndex > 0 && _currentIndex < steps.length - 1)
            AppButton(
              label: 'Skip setup',
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: _finishOnboarding,
            ),
        ],
      ),
    );
  }

  Widget _buildCompactTopBar(
    ThemeData theme,
    ColorScheme cs,
    List<({String label, IconData icon})> steps,
  ) {
    final totalPages = steps.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  children: [
                    TextSpan(
                      text:
                          'STEP ${(_currentIndex + 1).toString().padLeft(2, '0')}',
                      style: TextStyle(color: cs.primary),
                    ),
                    TextSpan(
                      text: ' / ${totalPages.toString().padLeft(2, '0')}',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                    TextSpan(
                      text: '  ·  ${steps[_currentIndex].label.toUpperCase()}',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                opacity: (_currentIndex > 0 && _currentIndex < totalPages - 1)
                    ? 1.0
                    : 0.0,
                duration: const Duration(milliseconds: 220),
                child: IgnorePointer(
                  ignoring:
                      !(_currentIndex > 0 && _currentIndex < totalPages - 1),
                  child: AppButton(
                    label: 'Skip',
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: _finishOnboarding,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(totalPages, (index) {
              final isActive = index <= _currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (_pageController.hasClients) {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.fastOutSlowIn,
                      );
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == totalPages - 1 ? 0 : 4,
                      top: 2,
                      bottom: 2,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 3,
                      decoration: BoxDecoration(
                        color: isActive
                            ? cs.primary
                            : cs.outlineVariant.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(
    ThemeData theme,
    ColorScheme cs,
    int totalPages,
    bool isWideScreen,
  ) {
    final hPad = isWideScreen ? 40.0 : 20.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_currentIndex > 0) ...[
            AppButton(
              label: 'Back',
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.medium,
              onPressed: _previousPage,
            ),
            const Spacer(),
          ],
          AppButton(
            label: _currentIndex == totalPages - 1 ? 'Get Started' : 'Continue',
            trailing: Icon(
              _currentIndex == totalPages - 1
                  ? Icons.check_rounded
                  : Icons.arrow_forward_rounded,
              size: 18,
            ),
            variant: AppButtonVariant.primary,
            size: AppButtonSize.medium,
            onPressed: _nextPage,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage(ThemeData theme, ColorScheme cs) {
    final highlights = [
      (
        icon: Icons.block_rounded,
        title: 'Zero Ads',
        body: 'Pure, distraction-free watching and reading.',
      ),
      (
        icon: Icons.sync_rounded,
        title: 'Tracker Sync',
        body: 'AniList, MAL, Simkl & Kitsu progress in sync.',
      ),
      (
        icon: Icons.extension_outlined,
        title: 'Extensible',
        body: 'Bring your own anime, manga & novel sources.',
      ),
    ];

    return _buildPageLayout(
      title: 'Welcome to ShonenX',
      description:
          'Your ad-free gateway to discovering, streaming, reading, and tracking anime and manga.',
      customIcon: SvgIcon(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 344 621" width="344" height="621"><g stroke-width="2" fill="none" stroke-linecap="butt"/><path d="M 159.2 515.84Q 166.12 520.83 167.49 521.49C 172.06 523.67 180.09 528.8 184.78 531.41Q 219.92 550.94 256.51 573.47A 1.26 1.25 -65 0 1 257.04 574.94C 255.87 578.46 254.22 582.5 252.75 585.21Q 244.45 600.59 237.19 614.43A 1.33 1.33 31.71 0 1 235.24 614.89C 227.06 608.94 218.45 604.55 210.01 599.29C 193.4 588.93 176.06 579.32 155.06 567.44Q 147.18 562.98 109.83 540.2C 97.04 532.4 86.29 526.57 73.9 519.4C 67.14 515.48 59.22 509.59 54.8 506.16Q 54.63 506.03 53.92 505.17A 0.91 0.91 67.15 0 1 54.52 503.69C 60.1 503.08 64.95 502.84 71.02 501.17Q 72.33 500.81 89.35 496.55Q 101.66 493.46 119.05 486.77Q 137.28 479.76 159.61 468.85Q 169.97 463.78 194.14 448.57Q 198.69 445.7 203.85 441.87C 219.98 429.89 235.19 416.97 246.26 404Q 250.1 399.5 260.39 386.16Q 280.24 360.41 289.24 329.69C 290.71 324.68 291.56 318.79 293.35 313.14A 0.5 0.49 88.01 0 0 292.7 312.53Q 290.93 313.24 289.53 314.32Q 275.18 325.41 259.57 331.8Q 253.98 334.09 246.22 336.73Q 239.58 339 232.5 340.59Q 212.63 345.05 192.01 345.14C 163.09 345.26 137.23 342.19 111.5 345.5Q 101.69 346.76 85.79 351.67C 80.44 353.33 73.16 356.98 69.08 359.11Q 63.45 362.04 54.21 367.96C 38.89 377.77 24.21 389.7 11.41 401.64A 0.81 0.8 -24.97 0 1 10.06 401.15Q 9.21 394.22 7.25 384.01C 5.72 376.06 5.82 365.35 5.83 356.96C 5.86 341.18 8.01 324.22 11.39 308.04Q 14.69 292.21 19.24 279.7C 22.19 271.57 25.72 262.08 29.61 254.31Q 32.87 247.81 35.45 242.42Q 39.76 233.38 50.97 216.26C 53.81 211.94 56.73 208.45 61.34 202.34Q 76.35 182.46 86.83 172.09Q 96.85 162.16 116.13 146.15Q 131.98 132.99 154.15 121.9Q 162.54 117.71 167.51 115.15Q 175.65 110.95 184.9 107.93A 0.32 0.32 54.25 0 0 184.99 107.37Q 182.33 105.39 178.73 103.35C 172.05 99.55 165.01 94.17 157.69 90.11Q 146.18 83.73 135.21 77.62Q 111.34 64.32 87.3 50.43Q 84.4 48.75 81.78 46.31A 0.63 0.62 -53.26 0 1 81.67 45.54Q 85.61 38.72 86.2 37.41Q 87.74 33.95 99.41 6.47A 1.75 1.74 27.99 0 1 101.97 5.69C 114.9 14.13 130.42 22.13 141.64 29.15C 151.11 35.08 168.97 44.59 182.1 52.6Q 190.98 58.01 199.78 62.68C 210.79 68.52 220.93 75.29 231.78 81.46Q 252.65 93.31 277 108.02Q 284.11 112.32 290.07 118.21A 0.91 0.91 47.25 0 1 290.02 119.55C 287.31 121.87 284.93 122.89 280.88 123.51Q 247.19 128.65 215.87 140.86Q 212.75 142.08 201.12 147.24C 181.62 155.89 163.5 166.89 146.05 179.81C 138.72 185.24 130.26 192.64 122.61 200.38C 114.38 208.71 105.26 217.66 97.8 227.79Q 83.36 247.43 73.61 265.09Q 64.38 281.83 59.62 297.32Q 54.45 314.15 54.24 315.49Q 53.81 318.24 53.72 319.52A 0.38 0.38 77.97 0 0 54.27 319.88Q 63.41 315.06 73.47 310.47Q 81.63 306.75 89.01 305.29Q 97.8 303.54 98.69 303.33Q 104.48 301.98 108.42 301.7C 113.46 301.34 123.39 299.54 130.57 299.45Q 149.37 299.21 168.51 300.3Q 184.06 301.19 199.89 300.28Q 217.38 299.27 230.8 295.3Q 255.83 287.87 275.41 273.42Q 297.99 256.74 317.97 233.19C 320.97 229.66 323.49 227 326.37 223.13Q 327.87 221.12 331.33 217.94A 0.78 0.78 40.63 0 1 332.29 217.87Q 333.59 218.76 334.03 220.38Q 337.96 234.72 338.76 240.26C 339.88 248.14 341.36 254.57 341.61 261.32Q 342.17 276.24 341.73 293.34Q 341.55 300.31 340.36 307.22Q 340.27 307.75 338.3 321.06Q 337.3 327.8 333.27 342.67Q 330.48 353.01 326 363.61Q 316.75 385.56 308.39 399.67Q 304.94 405.5 298.25 415.44Q 293.4 422.66 286.92 430.38Q 266.06 455.23 239.53 474.52Q 238.21 475.47 228.14 482.31C 214.59 491.51 200.62 498.95 184.69 505.92Q 176.14 509.67 169.38 511.59C 165.34 512.74 162.76 514.23 159.29 515.31A 0.3 0.3 -35.58 0 0 159.2 515.84Z" fill="#ff0000"/></svg>',
        size: 64,
        color: cs.primary,
      ),
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 28,
              runSpacing: 20,
              children: [
                for (final item in highlights)
                  SizedBox(
                    width: 210,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.icon, size: 22, color: cs.primary),
                        const SizedBox(height: 8),
                        Text(
                          item.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.body,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'WHAT ARE YOU EXPLORING?',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            AppButtonGroup<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.tv_rounded, size: 17),
                  label: Text('Anime'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.auto_stories_rounded, size: 17),
                  label: Text('Manga'),
                ),
                ButtonSegment(
                  value: 2,
                  icon: Icon(Icons.auto_awesome_rounded, size: 17),
                  label: Text('Both'),
                ),
              ],
              selected: {_selectedContentFocus},
              onSelectionChanged: (Set<int> newSelection) {
                final val = newSelection.first;
                setState(() => _selectedContentFocus = val);
                ref
                    .read(userHomeLayoutProvider.notifier)
                    .setupHomeLayoutForContentPreference(
                      includeAnime: val == 0 || val == 2,
                      includeManga: val == 1 || val == 2,
                    );
              },
              expandSegments: true,
              height: 42,
            ),
            const SizedBox(height: 24),
            Text(
              'COMMUNITY',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://discord.gg/Fp6HRPCsqe'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const SvgIcon(
                    '''<svg xmlns="http://www.w3.org/2000/svg" width="1em" height="1em" viewBox="0 0 24 24">
                        <path d="M0 0h24v24H0z" fill="none" />
                        <path fill="currentColor" d="M18.59 5.89c-1.23-.57-2.54-.99-3.92-1.23c-.17.3-.37.71-.5 1.04c-1.46-.22-2.91-.22-4.34 0c-.14-.33-.34-.74-.51-1.04c-1.38.24-2.69.66-3.92 1.23c-2.48 3.74-3.15 7.39-2.82 10.98c1.65 1.23 3.24 1.97 4.81 2.46c.39-.53.73-1.1 1.03-1.69c-.57-.21-1.11-.48-1.62-.79c.14-.1.27-.21.4-.31c3.13 1.46 6.52 1.46 9.61 0c.13.11.26.21.4.31c-.51.31-1.06.57-1.62.79c.3.59.64 1.16 1.03 1.69c1.57-.49 3.17-1.23 4.81-2.46c.39-4.17-.67-7.78-2.82-10.98Zm-9.75 8.78c-.94 0-1.71-.87-1.71-1.94s.75-1.94 1.71-1.94s1.72.87 1.71 1.94c0 1.06-.75 1.94-1.71 1.94m6.31 0c-.94 0-1.71-.87-1.71-1.94s.75-1.94 1.71-1.94s1.72.87 1.71 1.94c0 1.06-.75 1.94-1.71 1.94" />
                      </svg>''',
                    size: 20,
                    color: Colors.white,
                  ),
                  label: const Text('Discord'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF5865F2),
                    foregroundColor: Colors.white,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://github.com/roshancodespace/shonenx'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const SvgIcon(
                    '''<svg xmlns="http://www.w3.org/2000/svg" width="1em" height="1em" viewBox="0 0 16 16">
                        <path d="M0 0h16v16H0z" fill="none" />
                        <g fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5">
                          <path d="m5.75 14.25s-.5-2 .5-3c0 0-2 0-3.5-1.5s-1-4.5 0-5.5c-.5-1.5.5-2.5.5-2.5s1.5 0 2.5 1c1-.5 3.5-.5 4.5 0 1-1 2.5-1 2.5-1s1 1 .5 2.5c1 1 1.5 4 0 5.5s-3.5 1.5-3.5 1.5c1 1 .5 3 .5 3" />
                          <path d="m5.25 13.75c-1.5.5-3-.5-3.5-1" />
                        </g>
                      </svg>''',
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text('GitHub'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF24292E),
                    foregroundColor: Colors.white,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse('https://buymeacoffee.com/roshan.codespace'),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const SvgIcon(
                    '''<svg xmlns="http://www.w3.org/2000/svg" width="1em" height="1em" viewBox="0 0 512 512">
                        <path d="M0 0h512v512H0z" fill="none" />
                        <path fill="#fd0" d="M268.4 236.5c-18.4 7.9-39.3 16.8-66.3 16.8c-11.3 0-22.6-1.6-33.5-4.6l18.7 192.1c.7 8 4.3 15.5 10.2 21s13.7 8.5 21.7 8.5c0 0 26.5 1.4 35.4 1.4c9.5 0 38.1-1.4 38.1-1.4c8.1 0 15.8-3 21.7-8.5s9.6-12.9 10.2-21l20-212.2c-9-3.1-18-5.1-28.2-5.1c-17.4-.1-31.6 6-48 13" />
                        <path fill="#0d0c22" d="m431.3 136.8l-2.8-14.2c-2.5-12.7-8.3-24.8-21.4-29.4c-4.2-1.5-9-2.1-12.2-5.2s-4.2-7.8-4.9-12.2c-1.4-8.1-2.7-16.1-4.1-24.2c-1.2-6.9-2.2-14.7-5.4-21c-4.1-8.5-12.7-13.5-21.2-16.8c-4.4-1.6-8.8-3-13.4-4.1C324.6 4.1 302.2 2 280.3.8c-26.3-1.5-52.7-1-78.9 1.3c-19.5 1.8-40.1 3.9-58.7 10.7c-6.8 2.5-13.8 5.4-18.9 10.7c-6.3 6.4-8.4 16.4-3.8 24.4c3.3 5.7 8.9 9.7 14.8 12.4q11.55 5.1 24 7.8c22.9 5.1 46.7 7.1 70.1 7.9c26 1 52 .2 77.8-2.5c6.4-.7 12.8-1.5 19.1-2.5c7.5-1.2 12.3-11 10.1-17.8c-2.6-8.2-9.8-11.3-17.8-10.1c-1.2.2-2.4.4-3.5.5l-.9.1c-2.7.3-5.4.7-8.2 1c-5.6.6-11.3 1.1-16.9 1.5c-12.7.9-25.4 1.3-38 1.3c-12.5 0-24.9-.4-37.4-1.2c-5.7-.4-11.3-.8-17-1.4c-2.6-.3-5.1-.6-7.7-.9l-2.4-.3l-.5-.1l-2.5-.4c-5.2-.8-10.3-1.7-15.4-2.8c-.5-.1-1-.4-1.3-.8s-.5-.9-.5-1.5c0-.5.2-1 .5-1.5c.3-.4.8-.7 1.3-.8h.1c4.4-.9 8.9-1.7 13.4-2.5c1.5-.2 3-.5 4.5-.7c2.8-.2 5.6-.7 8.4-1c24.3-2.5 48.7-3.4 73.1-2.6c11.8.3 23.7 1 35.5 2.2c2.5.3 5.1.5 7.6.8c1 .1 1.9.3 2.9.4l2 .3c5.7.8 11.4 1.9 17 3.1c8.4 1.8 19.1 2.4 22.8 11.6c1.2 2.9 1.7 6.1 2.4 9.2l.8 3.9v.2c2 9.2 3.9 18.4 5.9 27.6q.15 1.05 0 2.1c-.1.7-.4 1.3-.8 1.9s-.9 1-1.5 1.4s-1.3.6-1.9.7h-.1l-1.2.2l-1.2.2c-3.8.5-7.6 1-11.3 1.4c-7.5.8-14.9 1.6-22.4 2.2c-14.9 1.2-29.7 2-44.7 2.4q-11.4.3-22.8.3c-30.2 0-60.4-1.8-90.5-5.3c-3.3-.4-6.5-.8-9.8-1.2c2.5.3-1.8-.2-2.7-.4c-2.1-.3-4.1-.6-6.2-.9c-6.9-1-13.8-2.3-20.8-3.4c-8.4-1.4-16.4-.7-23.9 3.4c-6.2 3.4-11.2 8.6-14.4 14.9c-3.3 6.8-4.2 14.1-5.7 21.4s-3.7 15.1-2.9 22.5c1.9 16.1 13.1 29.1 29.2 32c15.2 2.8 30.5 5 45.8 6.9c60.2 7.4 121 8.3 181.4 2.6l14.7-1.5c1.5-.2 3.1 0 4.5.5q2.25.75 3.9 2.4t2.4 3.9c.5 1.5.7 3 .5 4.5l-1.5 14.9c-3.1 30-6.2 60.1-9.2 90.1c-3.2 31.5-6.4 63.1-9.7 94.6c-.9 8.9-1.8 17.8-2.8 26.6c-.9 8.7-1 17.8-2.7 26.4c-2.6 13.6-11.8 21.9-25.2 25c-12.3 2.8-24.9 4.3-37.5 4.4c-14 .1-27.9-.5-41.9-.5c-14.9.1-33.2-1.3-44.7-12.4c-10.1-9.8-11.5-25-12.9-38.2c-1.8-17.5-3.7-35-5.5-52.4L158 284.7l-6.6-62.9c-.1-1-.2-2.1-.3-3.1c-.8-7.5-6.1-14.8-14.5-14.5c-7.2.3-15.3 6.4-14.5 14.5l4.9 46.6l10 96.4c2.9 27.4 5.7 54.8 8.6 82.2c.6 5.2 1.1 10.5 1.6 15.8c3.1 28.7 25.1 44.1 52.2 48.5c15.8 2.5 32.1 3.1 48.1 3.3c20.6.3 41.4 1.1 61.7-2.6c30-5.5 52.6-25.6 55.8-56.7c.9-9 1.8-18 2.8-27c3.1-29.7 6.1-59.4 9.1-89.2l10-97.1l4.6-44.5c.2-2.2 1.2-4.3 2.7-5.9s3.5-2.7 5.7-3.2c8.6-1.7 16.8-4.5 22.9-11.1c10-10.1 11.9-23.7 8.5-37.4m-323.1 9.6c.1-.1-.1 1.1-.2 1.6c-.1-.8 0-1.5.2-1.6m.8 6.5c.1 0 .3.2.5.6c-.3-.4-.6-.6-.5-.6m.8 1.1c.3.5.5.8 0 0m1.7 1.3l.1.1s-.1 0-.1-.1m288.2-2c-3.1 2.9-7.7 4.3-12.3 5c-51.5 7.6-103.8 11.5-155.9 9.8c-37.3-1.3-74.2-5.4-111.1-10.6c-3.6-.5-7.5-1.2-10-3.8c-4.7-5-2.4-15.2-1.2-21.2c1.1-5.6 3.3-13 9.9-13.8c10.3-1.2 22.3 3.1 32.6 4.7c12.3 1.9 24.7 3.4 37.1 4.5c52.9 4.8 106.7 4.1 159.4-3c9.6-1.3 19.2-2.8 28.7-4.5c8.5-1.5 17.9-4.4 23 4.4c3.5 6 4 14 3.4 20.8c-.1 2.9-1.4 5.7-3.6 7.7" />
                      </svg>''',
                    size: 18,
                  ),
                  label: const Text('Support'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDD00),
                    foregroundColor: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemePage(ThemeData theme, ColorScheme cs) {
    final themePrefs = ref.watch(themePrefsProvider);
    final notifier = ref.read(themePrefsProvider.notifier);

    final isDark =
        themePrefs.themeMode == ThemeMode.dark ||
        (themePrefs.themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    final curatedSchemes = [
      (AppScheme.deepBlue, 'Deep Blue', const Color(0xFF1565C0)),
      (AppScheme.redM3, 'Crimson', const Color(0xFFB3261E)),
      (AppScheme.sakura, 'Sakura', const Color(0xFFCE5B78)),
      (AppScheme.greenM3, 'Emerald', const Color(0xFF2E6C38)),
      (AppScheme.deepPurple, 'Purple', const Color(0xFF6750A4)),
      (AppScheme.mandyRed, 'Sunset', const Color(0xFFCD5758)),
    ];

    return _buildPageLayout(
      title: 'Appearance',
      description:
          'Fine-tune theme mode, accent palette, and curated presets to match your setup.',
      icon: Icons.palette_outlined,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'THEME MODE',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            AppButtonGroup<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_rounded, size: 17),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded, size: 17),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded, size: 17),
                  label: Text('Dark'),
                ),
              ],
              selected: {themePrefs.themeMode},
              onSelectionChanged: (Set<ThemeMode> newSelection) {
                notifier.updateTheme(
                  (p) => p.copyWith(themeMode: newSelection.first),
                );
              },
              expandSegments: true,
              height: 42,
            ),
            const SizedBox(height: 22),
            Text(
              'ACCENT PALETTE',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: curatedSchemes.map((scheme) {
                final isSelected = themePrefs.flexScheme == scheme.$1;
                return AppChip(
                  label: scheme.$2,
                  showBorder: false,
                  showCheckmark: false,
                  selected: isSelected,
                  avatar: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: scheme.$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onSelected: (_) => notifier.setStandardScheme(scheme.$1),
                );
              }).toList(),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: isDark
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 22),
                        AppCardGroup(
                          padding: EdgeInsets.zero,
                          children: [
                            AppCardSurface(
                              selected: themePrefs.useAmoled,
                              selectedColor: cs.primaryContainer.withValues(
                                alpha: 0.45,
                              ),
                              enableHaptics: true,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              onTap: () {
                                final val = !themePrefs.useAmoled;
                                notifier.updateTheme(
                                  (p) => p.copyWith(
                                    useAmoled: val,
                                    useGradients: val ? false : p.useGradients,
                                    useNoiseOverlay: val
                                        ? false
                                        : p.useNoiseOverlay,
                                    clearWallpaperSettings: val,
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.contrast_rounded,
                                    color: themePrefs.useAmoled
                                        ? cs.primary
                                        : cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Pure Black (AMOLED)',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          'Deep pitch-black backgrounds for OLED displays',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: themePrefs.useAmoled,
                                    onChanged: (val) {
                                      notifier.updateTheme(
                                        (p) => p.copyWith(
                                          useAmoled: val,
                                          useGradients: val
                                              ? false
                                              : p.useGradients,
                                          useNoiseOverlay: val
                                              ? false
                                              : p.useNoiseOverlay,
                                          clearWallpaperSettings: val,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 22),
            AppButton(
              label: 'Browse Theme Presets',
              icon: Icons.auto_awesome_rounded,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.medium,
              onPressed: () => PresetGallerySheet.show(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShellLayoutPage(ThemeData theme, ColorScheme cs) {
    final shellPrefs = ref.watch(shellPrefsProvider);
    final shellNotifier = ref.read(shellPrefsProvider.notifier);

    return ShellFrame(
      activeIndex: 0,
      onDestinationTap: (_) {},
      previewMode: true,
      child: _buildPageLayout(
        title: 'Navigation & Shell',
        description:
            'Pick a preset or customize how navigation bars and rails appear across the app.',
        icon: Icons.space_dashboard_outlined,
        theme: theme,
        cs: cs,
        customWidget: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PRESETS',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ShellPreset.forWidth(MediaQuery.sizeOf(context).width)
                    .map((preset) {
                      return AppChip(
                        label: preset.label,
                        showBorder: false,
                        showCheckmark: false,
                        selected: preset.matches(shellPrefs),
                        onSelected: (_) => shellNotifier.applyPreset(preset),
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'LAYOUT',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              AppButtonGroup<ShellLayoutMode>(
                expandSegments: true,
                selected: {shellPrefs.layoutMode},
                segments: ShellLayoutMode.values
                    .map((m) => ButtonSegment(value: m, label: Text(m.label)))
                    .toList(),
                onSelectionChanged: (sel) {
                  if (sel.isNotEmpty) shellNotifier.setLayoutMode(sel.first);
                },
              ),
              const SizedBox(height: 20),
              Text(
                'STYLE',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ShellStyle.values
                    .map(
                      (s) => AppChip(
                        label: s.label,
                        showBorder: false,
                        showCheckmark: false,
                        selected: shellPrefs.style == s,
                        onSelected: (_) => shellNotifier.setStyle(s),
                      ),
                    )
                    .toList(),
              ),
              if (_shouldShowExperimentalUiStep(context)) ...[
                const SizedBox(height: 24),
                Text(
                  'LARGE SCREEN & TV',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                AppCardGroup(
                  padding: EdgeInsets.zero,
                  children: [
                    AppCardSurface(
                      selected: ref.watch(
                        uiPrefsProvider.select((p) => p.useNewUi),
                      ),
                      selectedColor: cs.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      enableHaptics: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      onTap: () => ref
                          .read(uiPrefsProvider.notifier)
                          .setUseNewUi(!ref.read(uiPrefsProvider).useNewUi),
                      child: Row(
                        children: [
                          Icon(
                            Icons.tv_rounded,
                            color:
                                ref.watch(
                                  uiPrefsProvider.select((p) => p.useNewUi),
                                )
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Experimental TV UI',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Optimized for TV, desktop & large displays',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: ref.watch(
                              uiPrefsProvider.select((p) => p.useNewUi),
                            ),
                            onChanged: (val) => ref
                                .read(uiPrefsProvider.notifier)
                                .setUseNewUi(val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardStylePage(ThemeData theme, ColorScheme cs) {
    final uiPrefs = ref.watch(uiPrefsProvider);
    final uiNotifier = ref.read(uiPrefsProvider.notifier);

    final availableTargets = [
      _CardTarget.browse,
      if (_selectedContentFocus != 1) _CardTarget.watching,
      if (_selectedContentFocus != 0) _CardTarget.reading,
    ];

    final effectiveTarget = availableTargets.contains(_selectedCardTarget)
        ? _selectedCardTarget
        : _CardTarget.browse;

    final currentStyle = effectiveTarget == _CardTarget.watching
        ? uiPrefs.continueWatchingStyle
        : (effectiveTarget == _CardTarget.reading
              ? uiPrefs.continueReadingStyle
              : uiPrefs.cardStyle);

    final isWide = effectiveTarget == _CardTarget.watching
        ? uiPrefs.isContinueWatchingWide(currentStyle.name)
        : (effectiveTarget == _CardTarget.reading
              ? uiPrefs.isContinueReadingWide(currentStyle.name)
              : uiPrefs.isMediaCardWide(currentStyle.name));

    final styles = MediaCardStyle.values;

    final scale = ref.watch(themePrefsProvider.select((s) => s.uiScaleFactor));
    final isManga = _selectedContentFocus == 1;
    final isWatching = effectiveTarget == _CardTarget.watching;
    final isReading = effectiveTarget == _CardTarget.reading;
    final canToggleWide =
        currentStyle != MediaCardStyle.compact &&
        currentStyle != MediaCardStyle.cinematic &&
        currentStyle != MediaCardStyle.wideBanner;

    final layout = currentStyle.getScaledLayout(
      scale,
      isContinueWatching: isWatching,
      isContinueReading: isReading,
      isWideMode: isWide,
    );

    Widget previewCard;
    if (isWatching) {
      previewCard = ContinueCardLayout(
        variant: currentStyle.name,
        width: layout.width,
        height: layout.height,
        isActive: false,
        isLoading: false,
        isWideMode: isWide,
        title: "Frieren: Beyond Journey's End",
        subtitle: 'EP 18 • Well, It\'s a Long Journey',
        progress: 0.65,
        progressText: '14:20 / 24:00',
        badgeText: 'EP 18',
        imageUrl: 'https://cdn.myanimelist.net/images/anime/1015/138006.jpg',
        fallbackIcon: Icons.play_circle_outline_rounded,
        badgeType: 'WATCHING',
      );
    } else if (isReading) {
      previewCard = ContinueCardLayout(
        variant: currentStyle.name,
        width: layout.width,
        height: layout.height,
        isActive: false,
        isLoading: false,
        isWideMode: isWide,
        title: "Frieren: Beyond Journey's End",
        subtitle: 'Ch 45 • The First-Class Exam',
        progress: 0.75,
        progressText: 'Ch 45/60',
        badgeText: 'CH 45',
        imageUrl: 'https://cdn.myanimelist.net/images/anime/1015/138006.jpg',
        fallbackIcon: Icons.auto_stories_rounded,
        badgeType: 'READING',
      );
    } else {
      previewCard = MediaCard(
        media: UnifiedMedia(
          id: 'onboarding_preview',
          type: isManga ? MediaType.MANGA : MediaType.ANIME,
          title: const MediaTitle(english: "Frieren: Beyond Journey's End"),
          cover: 'https://cdn.myanimelist.net/images/anime/1015/138006.jpg',
          format: isManga ? 'Manga' : 'TV',
          score: 9.1,
          year: 2023,
          status: 'Finished',
          genres: const ['Adventure', 'Fantasy'],
        ),
        tag: 'onboarding_preview_card',
        progress: 0.65,
        progressText: isManga ? 'Ch 45/60' : 'Ep 18/28',
        style: currentStyle,
        onTap: () {},
      );
    }

    return _buildPageLayout(
      title: 'Card Presentation Style',
      description: isWatching
          ? 'Customize how continue watching anime episode cards look on your feed.'
          : (isReading
                ? 'Customize how continue reading manga chapter cards look on your feed.'
                : 'Customize how anime and manga discovery cards look throughout the app.'),
      icon: Icons.dashboard_outlined,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            AppButtonGroup<_CardTarget>(
              segments: [
                const ButtonSegment(
                  value: _CardTarget.browse,
                  icon: Icon(Icons.grid_view_rounded, size: 16),
                  label: Text('Browse'),
                ),
                if (_selectedContentFocus != 1)
                  const ButtonSegment(
                    value: _CardTarget.watching,
                    icon: Icon(Icons.play_circle_outline_rounded, size: 16),
                    label: Text('Watching'),
                  ),
                if (_selectedContentFocus != 0)
                  const ButtonSegment(
                    value: _CardTarget.reading,
                    icon: Icon(Icons.auto_stories_rounded, size: 16),
                    label: Text('Reading'),
                  ),
              ],
              selected: {effectiveTarget},
              onSelectionChanged: (set) {
                setState(() => _selectedCardTarget = set.first);
              },
              expandSegments: true,
              height: 40,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 236,
              child: Center(
                child: SizedBox(
                  width: layout.width,
                  height: layout.height,
                  child: previewCard,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'STYLE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (canToggleWide)
                  AppChip(
                    icon: isWide
                        ? Icons.table_rows_rounded
                        : Icons.crop_portrait_rounded,
                    label: isWide ? 'Wide' : 'Portrait',
                    showBorder: false,
                    showCheckmark: false,
                    selected: isWide,
                    onSelected: (_) {
                      if (isWatching) {
                        uiNotifier.toggleContinueWatchingWide(
                          currentStyle.name,
                        );
                      } else if (isReading) {
                        uiNotifier.toggleContinueReadingWide(currentStyle.name);
                      } else {
                        uiNotifier.toggleMediaCardWide(currentStyle.name);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: styles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final style = styles[index];
                  final isSelected = currentStyle == style;
                  return AppChip(
                    label: style.displayName,
                    showBorder: false,
                    showCheckmark: false,
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        if (isWatching) {
                          uiNotifier.updateContinueWatchingStyle(style);
                        } else if (isReading) {
                          uiNotifier.updateContinueReadingStyle(style);
                        } else {
                          uiNotifier.updateCardStyle(style);
                        }
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveryGuidePage(ThemeData theme, ColorScheme cs) {
    final discPrefs = ref.watch(discoveryPrefsProvider);
    final homeSections = ref.watch(userHomeLayoutProvider);
    final layoutNotifier = ref.read(userHomeLayoutProvider.notifier);

    final isTrackerMode = discPrefs.mode == MetadataMode.tracker;

    final isMangaMode = _selectedContentFocus == 1;
    final isBothMode = _selectedContentFocus == 2;
    final defaultMedia = isMangaMode ? MediaType.MANGA : MediaType.ANIME;
    final defaultLabel = isMangaMode ? 'Manga' : 'Anime';

    final hasContinue = homeSections.any(
      (s) => s.type == HomeSectionType.continueMedia,
    );
    final hasTrending = homeSections.any(
      (s) => s.trackerCategory == TrackerCategory.trending,
    );
    final hasUpcoming = homeSections.any(
      (s) => s.trackerCategory == TrackerCategory.upcoming,
    );
    final hasPopular = homeSections.any(
      (s) => s.trackerCategory == TrackerCategory.popular,
    );
    final hasTopRated = homeSections.any(
      (s) => s.trackerCategory == TrackerCategory.topRated,
    );

    bool hasLibraryStatus(TrackedStatus status) {
      return homeSections.any(
        (s) =>
            s.type == HomeSectionType.libraryStatus &&
            s.libraryStatus == status,
      );
    }

    final selectableStatuses = [
      TrackedStatus.watching,
      TrackedStatus.planning,
      TrackedStatus.completed,
      TrackedStatus.paused,
      TrackedStatus.dropped,
    ];

    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;

    final feedRowItems =
        <
          ({
            IconData icon,
            String title,
            String subtitle,
            bool selected,
            ValueChanged<bool> onToggle,
          })
        >[
          (
            icon: Icons.play_circle_outline_rounded,
            title: isMangaMode
                ? 'Continue Reading'
                : (isBothMode
                      ? 'Continue Watching & Reading'
                      : 'Continue Watching'),
            subtitle: 'Resume right where you left off',
            selected: hasContinue,
            onToggle: (val) {
              if (val) {
                if (isMangaMode) {
                  layoutNotifier.addSection(
                    const HomeSection(
                      id: 'continue_manga',
                      title: 'Continue Reading',
                      type: HomeSectionType.continueMedia,
                      targetMediaType: MediaType.MANGA,
                    ),
                  );
                } else if (isBothMode) {
                  layoutNotifier.addSection(
                    const HomeSection(
                      id: 'continue_anime',
                      title: 'Continue Watching',
                      type: HomeSectionType.continueMedia,
                      targetMediaType: MediaType.ANIME,
                    ),
                  );
                  layoutNotifier.addSection(
                    const HomeSection(
                      id: 'continue_manga',
                      title: 'Continue Reading',
                      type: HomeSectionType.continueMedia,
                      targetMediaType: MediaType.MANGA,
                    ),
                  );
                } else {
                  layoutNotifier.addSection(
                    const HomeSection(
                      id: 'continue_anime',
                      title: 'Continue Watching',
                      type: HomeSectionType.continueMedia,
                      targetMediaType: MediaType.ANIME,
                    ),
                  );
                }
              } else {
                final targets = homeSections
                    .where((s) => s.type == HomeSectionType.continueMedia)
                    .toList();
                for (final t in targets) {
                  layoutNotifier.removeSection(t.id);
                }
              }
            },
          ),
          if (isTrackerMode) ...[
            (
              icon: Icons.local_fire_department_rounded,
              title: 'Trending $defaultLabel',
              subtitle: 'What everyone is watching right now',
              selected: hasTrending,
              onToggle: (val) {
                if (val) {
                  layoutNotifier.addSection(
                    HomeSection(
                      id: 'trending_${defaultMedia.name}',
                      title: 'Trending $defaultLabel',
                      type: HomeSectionType.discovery,
                      trackerCategory: TrackerCategory.trending,
                      targetMediaType: defaultMedia,
                    ),
                  );
                } else {
                  final target = homeSections.firstWhereOrNull(
                    (s) => s.trackerCategory == TrackerCategory.trending,
                  );
                  if (target != null) layoutNotifier.removeSection(target.id);
                }
              },
            ),
            if (!isMangaMode)
              (
                icon: Icons.rocket_launch_rounded,
                title: 'Upcoming $defaultLabel',
                subtitle: 'Next season & announced releases',
                selected: hasUpcoming,
                onToggle: (val) {
                  if (val) {
                    layoutNotifier.addSection(
                      HomeSection(
                        id: 'upcoming_${defaultMedia.name}',
                        title: 'Upcoming $defaultLabel',
                        type: HomeSectionType.discovery,
                        trackerCategory: TrackerCategory.upcoming,
                        targetMediaType: defaultMedia,
                      ),
                    );
                  } else {
                    final target = homeSections.firstWhereOrNull(
                      (s) => s.trackerCategory == TrackerCategory.upcoming,
                    );
                    if (target != null) layoutNotifier.removeSection(target.id);
                  }
                },
              ),
            (
              icon: Icons.emoji_events_rounded,
              title: 'Popular $defaultLabel',
              subtitle: 'All-time community favorites',
              selected: hasPopular,
              onToggle: (val) {
                if (val) {
                  layoutNotifier.addSection(
                    HomeSection(
                      id: 'popular_${defaultMedia.name}',
                      title: 'Popular $defaultLabel',
                      type: HomeSectionType.discovery,
                      trackerCategory: TrackerCategory.popular,
                      targetMediaType: defaultMedia,
                    ),
                  );
                } else {
                  final target = homeSections.firstWhereOrNull(
                    (s) => s.trackerCategory == TrackerCategory.popular,
                  );
                  if (target != null) layoutNotifier.removeSection(target.id);
                }
              },
            ),
            (
              icon: Icons.star_rounded,
              title: 'Top Rated $defaultLabel',
              subtitle: 'Highest scored across trackers',
              selected: hasTopRated,
              onToggle: (val) {
                if (val) {
                  layoutNotifier.addSection(
                    HomeSection(
                      id: 'top_rated_${defaultMedia.name}',
                      title: 'Top Rated $defaultLabel',
                      type: HomeSectionType.discovery,
                      trackerCategory: TrackerCategory.topRated,
                      targetMediaType: defaultMedia,
                    ),
                  );
                } else {
                  final target = homeSections.firstWhereOrNull(
                    (s) => s.trackerCategory == TrackerCategory.topRated,
                  );
                  if (target != null) layoutNotifier.removeSection(target.id);
                }
              },
            ),
          ],
        ];

    final libraryChips = selectableStatuses.map((status) {
      final isSelected = hasLibraryStatus(status);
      final label = isMangaMode
          ? status.getLabelForMedia(MediaType.MANGA)
          : status.getLabelForMedia(MediaType.ANIME);
      return AppChip(
        label: label,
        showBorder: false,
        showCheckmark: false,
        selected: isSelected,
        onSelected: (val) {
          if (val) {
            layoutNotifier.addSection(
              HomeSection(
                id: 'library_${status.name}_${defaultMedia.name}',
                title: '$label $defaultLabel',
                type: HomeSectionType.libraryStatus,
                libraryStatus: status,
                targetMediaType: defaultMedia,
              ),
            );
          } else {
            final targets = homeSections
                .where(
                  (s) =>
                      s.type == HomeSectionType.libraryStatus &&
                      (s.libraryStatus == status || s.libraryStatus == null),
                )
                .toList();
            for (final t in targets) {
              layoutNotifier.removeSection(t.id);
            }
          }
        },
      );
    }).toList();

    final feedColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HOME FEED',
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            for (final item in feedRowItems)
              AppCardSurface(
                selected: item.selected,
                selectedColor: cs.primaryContainer.withValues(alpha: 0.45),
                enableHaptics: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                onTap: () => item.onToggle(!item.selected),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 18,
                      color: item.selected ? cs.primary : cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            item.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      item.selected
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      size: 18,
                      color: item.selected ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (!isTrackerMode) ...[
          const SizedBox(height: 10),
          Text(
            'Discovery rows load dynamically from your active extensions.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );

    final libraryColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LIBRARY ROWS',
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: libraryChips),
      ],
    );

    return _buildPageLayout(
      title: 'Home & Discovery',
      description:
          'Choose your metadata engine and toggle which sections appear on your Home feed.',
      icon: Icons.travel_explore_rounded,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DISCOVERY ENGINE',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            AppButtonGroup<MetadataMode>(
              segments: const [
                ButtonSegment(
                  value: MetadataMode.tracker,
                  label: Text('Tracker Feeds'),
                  icon: Icon(Icons.cloud_rounded, size: 17),
                ),
                ButtonSegment(
                  value: MetadataMode.source,
                  label: Text('Source Mode'),
                  icon: Icon(Icons.extension_rounded, size: 17),
                ),
              ],
              selected: {discPrefs.mode},
              onSelectionChanged: (val) {
                ref.read(discoveryPrefsProvider.notifier).setMode(val.first);
              },
              expandSegments: true,
              height: 42,
            ),
            const SizedBox(height: 8),
            Text(
              isTrackerMode
                  ? 'Powered by AniList & MyAnimeList discovery feeds.'
                  : 'Queries installed extension sources directly.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (isWideScreen)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: feedColumn),
                  const SizedBox(width: 28),
                  Expanded(child: libraryColumn),
                ],
              )
            else ...[
              feedColumn,
              const SizedBox(height: 22),
              libraryColumn,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSyncAndSourcesPage(ThemeData theme, ColorScheme cs) {
    final authTokens = ref.watch(authTokensProvider).value ?? {};
    final allTrackers = ref.watch(availableTrackersProvider);
    final trackers = allTrackers.whereType<RemoteTracker>().toList();
    final inbuiltCount = ref.watch(inbuiltAnimeSourcesProvider).length;
    final isRuntimeReady =
        ShonenXExtensionService.instance?.framework.runtimes
            .find('jvm')
            ?.status
            .isReady ??
        false;

    return _buildPageLayout(
      title: 'Sync & Sources',
      description:
          'Connect your tracking accounts and set up extension runtimes for streaming and reading.',
      icon: Icons.sync_rounded,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TRACKERS',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            AppCardGroup(
              padding: EdgeInsets.zero,
              children: trackers.map((tracker) {
                final isLoggedIn = authTokens.containsKey(tracker.type);
                final profile = tracker.type.getProfile(ref);
                final profileName = profile?.username;

                return AppCardSurface(
                  color: isLoggedIn
                      ? cs.primaryContainer.withValues(alpha: 0.35)
                      : null,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isLoggedIn
                              ? cs.primaryContainer
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: isLoggedIn
                            ? SmartImage(
                                imageUrl: profile?.avatarUrl ?? '',
                                width: 42,
                                height: 42,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: AppProgressIndicator(
                                    type: AppProgressType.circular,
                                    strokeWidth: 2,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.person_rounded,
                                  color: cs.onPrimaryContainer,
                                ),
                              )
                            : tracker.type.getIconWidget(
                                color: cs.onSurface,
                                size: 22,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tracker.type.displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              isLoggedIn
                                  ? 'Connected as ${profileName ?? 'User'}'
                                  : 'Not connected',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isLoggedIn
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                                fontWeight: isLoggedIn
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      AppButton(
                        label: isLoggedIn ? 'Unlink' : 'Link',
                        icon: isLoggedIn
                            ? Icons.logout_rounded
                            : Icons.login_rounded,
                        variant: isLoggedIn
                            ? AppButtonVariant.destructive
                            : AppButtonVariant.primary,
                        size: AppButtonSize.small,
                        onPressed: () {
                          if (isLoggedIn) {
                            ref
                                .read(authTokensProvider.notifier)
                                .logout(tracker);
                          } else {
                            ref
                                .read(authTokensProvider.notifier)
                                .login(tracker);
                          }
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              'EXTENSIONS & RUNTIME',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              inbuiltCount > 0
                  ? '$inbuiltCount inbuilt source(s) included. Add Aniyomi, Mihon, Kotatsu, or CloudStream extensions via the runtime bridge.'
                  : 'Install the Aniyomi & CloudStream runtime bridge to unlock community extensions.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: isRuntimeReady
                  ? 'Runtime Bridge Installed'
                  : 'Setup Aniyomi & CloudStream',
              icon: isRuntimeReady
                  ? Icons.check_circle_rounded
                  : Icons.download_rounded,
              variant: isRuntimeReady
                  ? AppButtonVariant.tonal
                  : AppButtonVariant.outlined,
              size: AppButtonSize.medium,
              isExpanded: true,
              onPressed: () => setState(() {
                showRuntimeSetupSheet(
                  context,
                  ref,
                  onComplete: () {
                    if (mounted) setState(() {});
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntegrationsPage(ThemeData theme, ColorScheme cs) {
    final rpcState = ref.watch(discordRpcProvider);
    final discordState = ref.watch(discordProvider);

    return _buildPageLayout(
      title: 'Integrations & Alerts',
      description: _isMobile
          ? 'Broadcast live activity to Discord and enable release reminders.'
          : 'Connect Discord Rich Presence automatically to your running desktop client.',
      icon: Icons.hub_outlined,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DISCORD RICH PRESENCE',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                AppCardSurface(
                  selected: rpcState.isEnabled,
                  selectedColor: cs.primaryContainer.withValues(alpha: 0.45),
                  enableHaptics: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  onTap: () => ref
                      .read(discordRpcProvider.notifier)
                      .toggleEnabled(!rpcState.isEnabled),
                  child: Row(
                    children: [
                      Icon(Icons.sync_rounded, color: cs.primary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Enable Discord RPC',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              _isMobile
                                  ? 'Display activity status via Gateway'
                                  : 'Auto-connects to desktop Discord client',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: rpcState.isEnabled,
                        onChanged: (val) => ref
                            .read(discordRpcProvider.notifier)
                            .toggleEnabled(val),
                      ),
                    ],
                  ),
                ),
                if (discordState.isLoggedIn)
                  AppCardSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFF5865F2),
                          backgroundImage: discordState.user?.avatarUrl != null
                              ? NetworkImage(discordState.user!.avatarUrl!)
                              : null,
                          child: discordState.user?.avatarUrl == null
                              ? const Icon(
                                  Icons.person,
                                  size: 18,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                discordState.user?.globalName ??
                                    discordState.user?.username ??
                                    'Discord Account',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Connected for Gateway Sync',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Disconnect',
                          variant: AppButtonVariant.destructive,
                          size: AppButtonSize.small,
                          onPressed: () {
                            ref.read(discordProvider.notifier).logout();
                          },
                        ),
                      ],
                    ),
                  )
                else if (!_isMobile)
                  AppCardSurface(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.desktop_windows_rounded,
                          size: 18,
                          color: Color(0xFF5865F2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Auto-detects running Discord app',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              Text(
                                'Token sign-in is optional on desktop.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Token Sign-in',
                          icon: Icons.key_rounded,
                          variant: AppButtonVariant.tonal,
                          size: AppButtonSize.small,
                          onPressed: () {
                            context.showDiscordLogin((token) async {
                              await ref
                                  .read(discordProvider.notifier)
                                  .loginWithToken(token);
                            });
                          },
                        ),
                      ],
                    ),
                  )
                else
                  AppCardSurface(
                    enableHaptics: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    onTap: () {
                      context.showDiscordLogin((token) async {
                        await ref
                            .read(discordProvider.notifier)
                            .loginWithToken(token);
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(
                          Icons.key_rounded,
                          size: 18,
                          color: Color(0xFF5865F2),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Sign in with Discord Token',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 480,
                child: DiscordRpcPreviewCard(
                  user: discordState.user,
                  settings: rpcState.customSettings,
                ),
              ),
            ),
            if (rpcState.isEnabled) ...[
              const SizedBox(height: 18),
              Text(
                'PRESENCE PRIVACY',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              AppCardGroup(
                padding: EdgeInsets.zero,
                children: [
                  for (final policy in DiscordRpcUpdatePolicy.values)
                    AppCardSurface(
                      selected: rpcState.customSettings.updatePolicy == policy,
                      enableHaptics: true,
                      onTap: () => ref
                          .read(discordRpcProvider.notifier)
                          .updateCustomSettings(
                            rpcState.customSettings.copyWith(
                              updatePolicy: policy,
                            ),
                          ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  policy.label,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color:
                                        rpcState.customSettings.updatePolicy ==
                                            policy
                                        ? cs.onPrimaryContainer
                                        : cs.onSurface,
                                  ),
                                ),
                                Text(
                                  policy.subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11.5,
                                    color:
                                        rpcState.customSettings.updatePolicy ==
                                            policy
                                        ? cs.onPrimaryContainer.withValues(
                                            alpha: 0.78,
                                          )
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (rpcState.customSettings.updatePolicy == policy)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: cs.onPrimaryContainer,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (_isMobile) ...[
              const SizedBox(height: 24),
              Text(
                'RELEASE & DOWNLOAD ALERTS',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Get notified the exact minute new episodes air and track background downloads.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Allow Notifications',
                icon: Icons.notifications_rounded,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.medium,
                isExpanded: true,
                onPressed: () async {
                  final notifGranted = await PermissionSheet.show(
                    context,
                    permission: Permission.notification,
                    title: 'Allow Notifications',
                    description:
                        'ShonenX needs notification access to keep you updated.',
                    rationale:
                        'This allows the app to show background download progress and notify you when new episodes of your tracked anime are released.',
                  );

                  bool alarmGranted = false;
                  if (Platform.isAndroid && mounted) {
                    alarmGranted = await PermissionSheet.show(
                      context,
                      permission: Permission.scheduleExactAlarm,
                      title: 'Exact Alarms',
                      description:
                          'Allow ShonenX to schedule precise notifications for release reminders.',
                      rationale:
                          'Android restricts background tasks. Exact alarm permission ensures you receive notifications at the exact minute an episode airs, rather than hours later.',
                    );
                  }

                  if (mounted) {
                    final String msg;
                    if (Platform.isAndroid) {
                      if (notifGranted && alarmGranted) {
                        msg = 'Notifications & Exact Alarms Enabled!';
                      } else if (notifGranted) {
                        msg = 'Notifications Enabled (Exact Alarms Denied)';
                      } else if (alarmGranted) {
                        msg = 'Exact Alarms Enabled (Notifications Denied)';
                      } else {
                        msg = 'Permissions Denied';
                      }
                    } else {
                      msg = notifGranted
                          ? 'Notifications Enabled!'
                          : 'Notifications Denied';
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(msg),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReadyPage(ThemeData theme, ColorScheme cs) {
    final themePrefs = ref.watch(themePrefsProvider);
    final uiPrefs = ref.watch(uiPrefsProvider);
    final shellPrefs = ref.watch(shellPrefsProvider);
    final discoveryMode = ref.watch(
      discoveryPrefsProvider.select((p) => p.mode),
    );
    final focusLabel = switch (_selectedContentFocus) {
      0 => 'Anime',
      1 => 'Manga',
      _ => 'Anime & Manga',
    };
    final themeLabel = switch (themePrefs.themeMode) {
      ThemeMode.dark => themePrefs.useAmoled ? 'Dark (AMOLED)' : 'Dark',
      ThemeMode.light => 'Light',
      ThemeMode.system => 'System',
    };
    final summary = [
      (label: 'FOCUS', value: focusLabel),
      (label: 'THEME', value: themeLabel),
      (label: 'CARDS', value: uiPrefs.cardStyle.displayName),
      (label: 'NAV', value: shellPrefs.layoutMode.name.toUpperCase()),
      (
        label: 'DISCOVERY',
        value: discoveryMode == MetadataMode.tracker
            ? 'Tracker Feeds'
            : 'Source Mode',
      ),
    ];

    return _buildPageLayout(
      title: 'You\'re All Set',
      description:
          'Everything is configured. You can always fine-tune any of these preferences later in Settings.',
      icon: Icons.check_circle_outline_rounded,
      theme: theme,
      cs: cs,
      customWidget: Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Wrap(
          spacing: 32,
          runSpacing: 20,
          children: [
            for (final item in summary)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageLayout({
    required String title,
    required String description,
    IconData? icon,
    Widget? customIcon,
    required ThemeData theme,
    required ColorScheme cs,
    Widget? customWidget,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= 840;
        final hPad = isWideScreen ? 40.0 : 20.0;
        final vPad = isWideScreen ? 24.0 : 14.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > vPad * 2
                  ? constraints.maxHeight - vPad * 2
                  : constraints.maxHeight,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (customIcon != null || icon != null) ...[
                  customIcon ??
                      Icon(
                        icon,
                        size: isWideScreen ? 42 : 36,
                        color: cs.primary,
                      ),
                  const SizedBox(height: 14),
                ],
                Text(
                  title,
                  style:
                      (isWideScreen
                              ? theme.textTheme.headlineLarge
                              : theme.textTheme.headlineSmall)
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                          ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                    fontSize: 15,
                  ),
                ),
                if (customWidget != null) customWidget,
              ],
            ),
          ),
        );
      },
    );
  }
}
