import 'package:shonenx/features/insights/insights_repository.dart';

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/network/doh/doh_provider.dart';
import 'package:shonenx/core/network/doh/doh_resolver.dart';
import 'package:shonenx/core/services/security_service.dart';
import 'package:shonenx/features/security/presentation/widgets/pin_input_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/app_lock_provider.dart';
import 'package:shonenx/shared/providers/doh_prefs_provider.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

class SecuritySettingsScreen extends ConsumerWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final prefs = ref.watch(securityPrefsProvider);
    final dohPrefs = ref.watch(dohPrefsProvider);
    final isMobile = Platform.isAndroid || Platform.isIOS;
    final bioCapabilityAsync = ref.watch(biometricCapabilityProvider);

    return AppScaffold(
      title: context.t.settings.security,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 50),
        children: [
          AppCardGroup(
            children: [
              Builder(
                builder: (context) => Material(
                  color: prefs.isAppLockEnabled
                      ? cs.primaryContainer.withValues(alpha: 0.45)
                      : cs.surfaceContainerLow,
                  borderRadius: AppCardScope.radiusOf(context),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: prefs.isAppLockEnabled
                                ? cs.primaryContainer
                                : cs.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            prefs.isAppLockEnabled
                                ? Icons.shield_rounded
                                : Icons.shield_outlined,
                            size: 26,
                            color: prefs.isAppLockEnabled
                                ? cs.onPrimaryContainer
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prefs.isAppLockEnabled
                                    ? context.t.security.appLockActive
                                    : context.t.security.appLockDisabled,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                prefs.isAppLockEnabled
                                    ? (isMobile && prefs.useBiometrics
                                          ? context.t.security.protectedPinBio
                                          : context.t.security.protectedPin)
                                    : context.t.security.setupPinPrompt,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          SettingsSection(
            title: context.t.security.appLockSection,
            children: [
              SettingsSwitchTile(
                icon: Icons.lock_outline_rounded,
                title: context.t.security.enableAppLock,
                subtitle: context.t.security.enableAppLockSubtitle,
                value: prefs.isAppLockEnabled,
                onChanged: (enabled) async {
                  if (enabled) {
                    if (!prefs.hasPin) {
                      final success = await PinInputSheet.show(
                        context: context,
                        flowType: PinFlowType.setup,
                      );
                      if (success == true) {
                        await ref
                            .read(securityPrefsProvider.notifier)
                            .refreshPinStatus();
                        await ref
                            .read(securityPrefsProvider.notifier)
                            .setAppLockEnabled(true);
                      }
                    } else {
                      await ref
                          .read(securityPrefsProvider.notifier)
                          .setAppLockEnabled(true);
                    }
                  } else {
                    final verified = await PinInputSheet.show(
                      context: context,
                      flowType: PinFlowType.verify,
                      customTitle: context.t.security.disableAppLock,
                      customSubtitle: context.t.security.disableAppLockSubtitle,
                    );
                    if (verified == true) {
                      await ref
                          .read(securityPrefsProvider.notifier)
                          .setAppLockEnabled(false);
                    }
                  }
                },
              ),
              if (prefs.isAppLockEnabled) ...[
                SettingsNavTile(
                  icon: Icons.pin_outlined,
                  title: context.t.security.changePin,
                  subtitle: context.t.security.changePinSubtitle,
                  onTap: () async {
                    final changed = await PinInputSheet.show(
                      context: context,
                      flowType: PinFlowType.change,
                    );
                    if (changed == true && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.t.security.pinUpdated)),
                      );
                    }
                  },
                ),
                if (isMobile)
                  ...bioCapabilityAsync.when(
                    data: (capability) {
                      final isSupported = capability.canAuthenticate;
                      return [
                        SettingsSwitchTile(
                          icon: Icons.fingerprint_rounded,
                          title: context.t.security.biometricUnlock,
                          subtitle: capability.hardwareDescription,
                          value: prefs.useBiometrics && isSupported,
                          onChanged: isSupported
                              ? (useBio) async {
                                  if (useBio) {
                                    final securityService = ref.read(
                                      securityServiceProvider,
                                    );
                                    final success = await securityService
                                        .authenticateBiometrics(
                                          reason: context
                                              .t
                                              .security
                                              .confirmBiometricsReason,
                                        );
                                    if (success) {
                                      await ref
                                          .read(securityPrefsProvider.notifier)
                                          .setUseBiometrics(true);
                                    }
                                  } else {
                                    await ref
                                        .read(securityPrefsProvider.notifier)
                                        .setUseBiometrics(false);
                                  }
                                }
                              : null,
                        ),
                        if (prefs.useBiometrics && isSupported)
                          SettingsSwitchTile(
                            icon: Icons.flash_on_outlined,
                            title: context.t.security.autoPromptBiometrics,
                            subtitle:
                                context.t.security.autoPromptBiometricsSubtitle,
                            value: prefs.autoPromptBiometrics,
                            onChanged: (val) {
                              ref
                                  .read(securityPrefsProvider.notifier)
                                  .setAutoPromptBiometrics(val);
                            },
                          ),
                      ];
                    },
                    loading: () => const [],
                    error: (_, __) => const [],
                  ),
                SettingsDropdownTile<LockTimeout>(
                  icon: Icons.timer_outlined,
                  title: context.t.security.autoLockTimeout,
                  value: prefs.lockTimeout,
                  items: LockTimeout.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref
                          .read(securityPrefsProvider.notifier)
                          .setLockTimeout(val);
                    }
                  },
                ),
              ],
            ],
          ),

          SettingsSection(
            title: context.t.security.privacySection,
            children: [
              SettingsSwitchTile(
                icon: Icons.visibility_off_outlined,
                title: context.t.security.incognitoMode,
                subtitle: context.t.security.incognitoSubtitle,
                value: prefs.incognitoMode,
                onInfoCallback: () => _showIncognitoInfoSheet(context),
                onChanged: (val) {
                  ref
                      .read(securityPrefsProvider.notifier)
                      .setIncognitoMode(val);
                },
              ),
              SettingsSwitchTile(
                icon: Icons.insights_rounded,
                title: 'Record activity',
                subtitle: 'Store watch and reading time on this device. Incognito always pauses recording.',
                value: prefs.recordActivity,
                onChanged: (value) => ref
                    .read(securityPrefsProvider.notifier)
                    .setRecordActivity(value),
              ),
              SettingsActionTile(
                icon: Icons.delete_outline_rounded,
                title: 'Clear activity data',
                subtitle: 'Keeps your history and tracker progress.',
                isDestructive: true,
                onTap: () {
                  final repository = ref.read(insightsRepositoryProvider);
                  ConfirmationBottomSheet.show(
                    context,
                    title: 'Clear activity data?',
                    message: 'Recorded watch and reading sessions will be deleted permanently.',
                    confirmText: 'Clear',
                    isDestructive: true,
                    onConfirm: () async {
                      try {
                        await repository.clear();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Activity data cleared'),
                            ),
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not clear activity data'),
                            ),
                          );
                        }
                      }
                    },
                  );
                },
              ),
            ],
          ),

          SettingsSection(
            title: context.t.security.networkDnsSection,
            child: SettingsDropdownTile<DohProvider>(
              icon: Icons.dns_outlined,
              title: context.t.security.dohTitle,
              subtitle: dohPrefs.provider.description,
              value: dohPrefs.provider,
              items: DohProvider.values
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.title)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  ref.read(dohPrefsProvider.notifier).setProvider(val);
                }
              },
              onInfoCallback: () => _showDohInfoSheet(context),
            ),
          ),

          if (prefs.isAppLockEnabled)
            SettingsSection(
              title: context.t.security.actionsSection,
              children: [
                SettingsActionTile(
                  icon: Icons.lock_clock_outlined,
                  title: context.t.security.lockNow,
                  subtitle: context.t.security.lockNowSubtitle,
                  onTap: () => ref.read(appLockProvider.notifier).lock(),
                ),
                SettingsActionTile(
                  icon: Icons.delete_forever_outlined,
                  title: context.t.security.resetTitle,
                  subtitle: context.t.security.resetSubtitle,
                  isDestructive: true,
                  onTap: () {
                    ConfirmationBottomSheet.show(
                      context,
                      title: context.t.security.resetTitle,
                      message: context.t.security.resetConfirmMessage,
                      confirmText: context.t.common.reset,
                      isDestructive: true,
                      onConfirm: () async {
                        final verified = await PinInputSheet.show(
                          context: context,
                          flowType: PinFlowType.remove,
                        );
                        if (verified == true && context.mounted) {
                          await ref
                              .read(securityPrefsProvider.notifier)
                              .disableAppLock();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.t.security.settingsResetSnack,
                                ),
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showIncognitoInfoSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final t = context.t;

    AppSheet.show(
      context: context,
      title: t.security.incognitoMode,
      titleIcon: Icons.visibility_off_outlined,
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          Builder(
            builder: (context) => Material(
              color: cs.surfaceContainerLow,
              borderRadius: AppCardScope.radiusOf(context),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.security.incognitoSheetHeading,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.security.incognitoSheetBody,
                      style: textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Builder(
            builder: (context) => Material(
              color: cs.secondaryContainer.withValues(alpha: 0.65),
              borderRadius: AppCardScope.radiusOf(context),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.pause_circle_outline_rounded,
                      size: 22,
                      color: cs.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.security.incognitoSheetPauseNote,
                        style: textTheme.bodySmall?.copyWith(
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Builder(
            builder: (context) => Material(
              color: cs.surfaceContainerLow,
              borderRadius: AppCardScope.radiusOf(context),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  t.security.incognitoSheetFooter,
                  style: textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDohInfoSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final t = context.t;

    AppSheet.show(
      context: context,
      title: t.security.dohTitle,
      titleIcon: Icons.dns_outlined,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardGroup(
            padding: EdgeInsets.zero,
            children: [
              Builder(
                builder: (context) => Material(
                  color: cs.surfaceContainerLow,
                  borderRadius: AppCardScope.radiusOf(context),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.security.dohSheetHeading,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.security.dohSheetBody,
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Builder(
                builder: (context) => Material(
                  color: cs.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: AppCardScope.radiusOf(context),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.security.dohCloudflareNote,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.security.dohGoogleNote,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.security.dohSystemNote,
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _DohTestWidget(),
        ],
      ),
    );
  }
}

class _DohTestWidget extends ConsumerStatefulWidget {
  const _DohTestWidget();

  @override
  ConsumerState<_DohTestWidget> createState() => _DohTestWidgetState();
}

class _DohTestWidgetState extends ConsumerState<_DohTestWidget> {
  bool _isTesting = false;
  DohTestResult? _result;

  Future<void> _runTest() async {
    setState(() {
      _isTesting = true;
      _result = null;
    });

    final currentProvider = ref.read(dohPrefsProvider).provider;
    final res = await DohResolver.instance.testLookup(
      provider: currentProvider,
    );

    if (mounted) {
      setState(() {
        _isTesting = false;
        _result = res;
      });
    }
  }

  void _clearDnsCache() {
    DohResolver.instance.clearCache();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.t.security.dnsCacheFlushed),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dohPrefs = ref.watch(dohPrefsProvider);
    final t = context.t;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: _isTesting ? t.security.testingDns : t.security.testDns,
                icon: Icons.speed_rounded,
                variant: AppButtonVariant.tonal,
                isLoading: _isTesting,
                isExpanded: true,
                onPressed: _isTesting ? null : _runTest,
              ),
            ),
            const SizedBox(width: 8),
            AppIconButton(
              size: 44,
              radius: 14,
              backgroundColor: cs.secondaryContainer,
              foregroundColor: cs.onSecondaryContainer,
              tooltip: t.security.flushDnsCache,
              onPressed: _clearDnsCache,
              icon: const Icon(Icons.cleaning_services_outlined),
            ),
          ],
        ),
        if (_result != null) ...[
          const SizedBox(height: 12),
          Material(
            color: _result!.success
                ? Colors.green.withValues(alpha: 0.12)
                : cs.errorContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    _result!.success
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: _result!.success ? Colors.green : cs.error,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _result!.success
                              ? '${dohPrefs.provider.title} (${_result!.latencyMs} ms)'
                              : t.security.testFailed,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _result!.success ? Colors.green : cs.error,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _result!.success
                              ? t.security.resolvedTo(
                                  addresses: _result!.addresses
                                      .take(3)
                                      .join(', '),
                                )
                              : (_result!.errorMessage ?? t.common.unknown),
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
