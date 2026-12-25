import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/snackbar_utils.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_badge.dart';
import 'package:shonenx/features/extensions/providers/addon_consent_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:url_launcher/url_launcher.dart';

/// Shared sheet displaying addon capabilities, external `/configure` link with
/// URL update flow, and opt-in privacy toggle for activity events.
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
    final service = ShonenXExtensionService.instance;
    final engine = _engine;
    if (service == null || engine == null) return;
    setState(() => _isSaving = true);
    try {
      final normalized = engine.normalizeRepositoryUrl(_urlController.text);
      await engine.addRepository(normalized, mediaTypes: {widget.source.mediaType});
      final updated = await engine.fetchAvailable(
        mediaType: widget.source.mediaType,
        forceRefresh: true,
      );
      final match = updated
          .where((s) => s.id == widget.source.id || s.repoUrl == normalized)
          .firstOrNull;
      if (match != null) {
        await service.framework.install(match);
        await service.refreshInstalledSources();
      }
      if (mounted) {
        final messengerContext = Navigator.of(context).context;
        Navigator.of(context).pop();
        SnackbarUtils.show(
          messengerContext,
          'Updated ${widget.source.name}',
          isSuccess: true,
        );
      }
    } catch (e) {
      if (mounted) {
        SnackbarUtils.show(
          context,
          'Failed to update configuration: $e',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = _capabilityLabels();
    final configUrl = _engine?.configurationUrl(widget.source);
    final supportsEvents = _caps.playerEvents || _caps.libraryEvents;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.source.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (labels.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final label in labels) ExtensionBadge(label: label),
              ],
            ),
          if (configUrl != null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: 'Open Configuration Page',
              icon: Icons.open_in_new_rounded,
              isExpanded: true,
              onPressed: _openConfigurePage,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _urlController,
              labelText: 'Configured Manifest URL',
              hintText: 'stremio://... or https://.../manifest.json',
            ),
            const SizedBox(height: 10),
            AppButton(
              label: 'Save Configuration',
              isLoading: _isSaving,
              isExpanded: true,
              onPressed: _isSaving ? null : _applyConfiguredUrl,
            ),
          ],
          if (supportsEvents) ...[
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Share playback & library activity'),
              subtitle: const Text(
                'Off by default. Sends watch progress or library changes only to this addon.',
              ),
              value: _consentGranted,
              onChanged: (value) async {
                await ref
                    .read(addonConsentStoreProvider)
                    .setConsent(widget.source, value);
                if (mounted) setState(() => _consentGranted = value);
              },
            ),
          ],
        ],
      ),
    );
  }
}
