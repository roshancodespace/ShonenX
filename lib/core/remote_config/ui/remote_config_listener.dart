import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shonenx/core/remote_config/providers/remote_config_provider.dart';
import 'package:shonenx/core/remote_config/ui/remote_config_ui.dart';
import 'package:shonenx/core/remote_config/services/remote_config_service.dart';

class RemoteConfigListener extends ConsumerWidget {
  final Widget child;

  const RemoteConfigListener({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(remoteConfigStateProvider);

    // Handle error states from remote config
    if (configAsync.hasError) {
      final error = configAsync.error;
      if (error is RemoteConfigException) {
        // Version mismatch or application disabled - show appropriate UI
        if (error.message.contains('version') || error.message.contains('Version')) {
          return _buildVersionMismatchScreen(context, error.message);
        } else if (error.message.contains('disabled')) {
          return RemoteConfigUI.buildApplicationDisabledScreen(context);
        }
      }
      // For other errors, show disabled screen as fail-safe
      return RemoteConfigUI.buildApplicationDisabledScreen(context);
    }

    final config = configAsync.value;

    if (config != null && !config.applicationEnabled) {
      return RemoteConfigUI.buildApplicationDisabledScreen(context);
    }

    return child;
  }

  Widget _buildVersionMismatchScreen(BuildContext context, String minimumVersion) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.system_update_rounded, size: 80, color: cs.primary),
              const SizedBox(height: 24),
              Text(
                'Update Required',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'A critical update to version $minimumVersion is required to continue using the application.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: cs.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  const url = 'https://github.com/roshancodespace/shonenx/releases/latest';
                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.download),
                label: const Text('Download Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
