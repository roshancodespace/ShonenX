import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class RawConfigOverrideSheet {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String initialValue,
    required ValueChanged<String> onSave,
    String hintText = 'e.g. key=value or property override per line',
  }) {
    final controller = TextEditingController(text: initialValue);
    final cs = Theme.of(context).colorScheme;

    return AppDialog.show(
      context: context,
      title: title,
      icon: Icon(Icons.warning_amber_rounded, color: cs.error),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.errorContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cs.error.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: cs.error, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.t.settings.useCautionRawConfigurationOverrides,
                    style: TextStyle(color: cs.onErrorContainer, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: controller,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: hintText,
              border: const OutlineInputBorder(),
              labelText: context.t.settings.rawConfigurationStrings,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            onSave(controller.text.trim());
            Navigator.pop(context);
          },
          child: Text(context.t.settings.saveOverride),
        ),
      ],
    ).whenComplete(() => controller.dispose());
  }
}
