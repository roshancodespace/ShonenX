import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/snackbar_utils.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_badge.dart';
import 'package:shonenx/features/extensions/providers/addon_consent_provider.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:url_launcher/url_launcher.dart';

class AddonConfigureSheet extends ConsumerStatefulWidget {
  final fw.ExtensionSource source;

  const AddonConfigureSheet({super.key, required this.source});

  static Future<void> show(BuildContext context, fw.ExtensionSource source) =>
      AppSheet.showContent(
        context: context,
        useRootNavigator: false,
        builder: (_) => AddonConfigureSheet(source: source),
      );

  @override
  ConsumerState<AddonConfigureSheet> createState() =>
      _AddonConfigureSheetState();
}

class _AddonConfigureSheetState extends ConsumerState<AddonConfigureSheet> {
  late final TextEditingController _urlController;
  bool _consentGranted = false;
  bool _isSaving = false;

  fw.SourceCapabilities get _caps => widget.source.capabilities;

  fw.ExtensionEngine? get _engine => ShonenXExtensionService
      .instance
      ?.framework
      .engines
      .find(widget.source.engineId);

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.source.repoUrl ?? '');
    if (_caps.playerEvents || _caps.libraryEvents) {
      ref.read(addonConsentStoreProvider).hasConsent(widget.source).then((val) {
        if (mounted) setState(() => _consentGranted = val);
      });
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  List<String> _capabilityLabels() => [
    if (_caps.catalog) 'Catalog',
    if (_caps.search) 'Search',
    if (_caps.metadata) 'Metadata',
    if (_caps.streams) 'Streams',
    if (_caps.subtitles) 'Subtitles',
    if (_caps.directById) 'Direct ID',
    if (_caps.p2p) 'P2P',
    if (_caps.adult) '18+',
    if (_caps.playerEvents || _caps.libraryEvents) 'Events',
  ];

  Future<void> _openConfigurePage() async {
    final configUrl = _engine?.configurationUrl(widget.source);
    if (configUrl == null) return;
    final uri = Uri.tryParse(configUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _applyConfiguredUrl() async {
    final engine = _engine;
    if (engine == null) return;
    setState(() => _isSaving = true);
    try {
      final adapter = ref.read(extensionAdapterProvider);
      if (widget.source.engineId == 'stremio') {
        await adapter.replaceStremioAddonUrl(
          widget.source,
          _urlController.text,
          http: ref.read(httpClientProvider),
        );
      } else {
        final service = ShonenXExtensionService.instance;
        if (service == null) return;
        String normalized;
        try {
          normalized = engine.normalizeRepositoryUrl(_urlController.text);
        } on FormatException catch (e) {
          if (mounted) {
            SnackbarUtils.show(
              context,
              'Invalid repository URL: ${e.message}',
              isError: true,
            );
          }
          return;
        }
        await engine.addRepository(
          normalized,
          mediaTypes: {widget.source.mediaType},
        );
        final updated = await engine.fetchAvailable(
          mediaType: widget.source.mediaType,
          forceRefresh: true,
        );
        final match =
            updated.where((s) => s.repoUrl == normalized).firstOrNull ??
            updated.where((s) => s.id == widget.source.id).firstOrNull;
        if (match == null) {
          throw StateError('No addon manifest found at $normalized');
        }
        await service.framework.install(match);
        await service.refreshInstalledSources();
      }
      if (!mounted) return;
      ref.invalidate(activeExtReposProvider);
      ref.invalidateAllSources();
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      final colorScheme = Theme.of(context).colorScheme;
      Navigator.of(context).pop();
      if (overlay != null && overlay.mounted) {
        SnackbarUtils.showWithOverlay(
          overlay,
          colorScheme,
          'Updated ${widget.source.name}',
          isSuccess: true,
        );
      }
    } catch (e) {
      var message = e.toString();
      if (message.startsWith('Exception: ')) {
        message = message.substring('Exception: '.length);
      } else if (message.startsWith('FormatException: ')) {
        message = message.substring('FormatException: '.length);
      }
      if (mounted) {
        SnackbarUtils.show(
          context,
          'Failed to update configuration: $message',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = _capabilityLabels();
    final configUrl = _engine?.configurationUrl(widget.source);
    final supportsEvents = _caps.playerEvents || _caps.libraryEvents;
    final engineName = _engine?.displayName ?? widget.source.engineId;

    return AppSheet(
      title: widget.source.name,
      subtitle: '$engineName • v${widget.source.version}',
      titleIcon: Icons.tune_rounded,
      footer: configUrl != null
          ? Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    variant: AppButtonVariant.tonal,
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Save',
                    isLoading: _isSaving,
                    onPressed: _isSaving ? null : _applyConfiguredUrl,
                  ),
                ),
              ],
            )
          : AppButton(
              label: 'Done',
              isExpanded: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (labels.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final label in labels) ExtensionBadge(label: label),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (configUrl != null) ...[
              SettingsGroup(
                padding: EdgeInsets.zero,
                children: [
                  SettingsActionTile(
                    icon: Icons.open_in_new_rounded,
                    title: 'Open Configuration Page',
                    subtitle: 'Configure in browser, then paste the URL below.',
                    onTap: _openConfigurePage,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _urlController,
                labelText: 'Configured Manifest URL',
                hintText: 'stremio://... or https://.../manifest.json',
                keyboardType: TextInputType.url,
              ),
            ],
            if (supportsEvents) ...[
              if (configUrl != null) const SizedBox(height: 16),
              SettingsGroup(
                padding: EdgeInsets.zero,
                children: [
                  SettingsSwitchTile(
                    icon: Icons.sync_rounded,
                    title: 'Share playback & library activity',
                    subtitle: 'Off by default. Sent only to this addon.',
                    value: _consentGranted,
                    onChanged: (value) async {
                      await ref
                          .read(addonConsentStoreProvider)
                          .setConsent(widget.source, value);
                      if (mounted) setState(() => _consentGranted = value);
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
