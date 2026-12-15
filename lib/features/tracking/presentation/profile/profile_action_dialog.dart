part of 'profile_panel.dart';

Future<bool> runProfileAction(
  BuildContext context,
  ProfileAction action,
) async {
  if (action.fields.isNotEmpty ||
      action.kind == ProfileActionKind.delete ||
      action.kind == ProfileActionKind.unfavorite) {
    return await AppDialog.show<bool>(
          context: context,
          title: action.label,
          maxWidth: 500,
          barrierDismissible: false,
          showCloseButton: false,
          wrapScrollable: false,
          child: _ProfileActionDialogContent(action: action),
        ) ??
        false;
  }
  try {
    await action.run(const {});
    return true;
  } catch (error) {
    if (context.mounted) {
      AppSnackbar.error(context, profileError(error));
    }
    return false;
  }
}

class _ProfileActionDialogContent extends StatefulWidget {
  const _ProfileActionDialogContent({required this.action});
  final ProfileAction action;
  @override
  State<_ProfileActionDialogContent> createState() =>
      _ProfileActionDialogContentState();
}

class _ProfileActionDialogContentState
    extends State<_ProfileActionDialogContent> {
  final _form = GlobalKey<FormState>();
  late final Map<String, String> _values = {
    for (final field in widget.action.fields) field.key: field.value,
  };

  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_form.currentState?.validate() == false) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final values = _values.map((key, value) => MapEntry(key, value.trim()));
      await widget.action.run(values);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = profileError(error);
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDelete =
        widget.action.kind == ProfileActionKind.delete ||
        widget.action.kind == ProfileActionKind.unfavorite;

    Widget buildField(ProfileField field) {
      final isBoolToggle =
          field.options.length == 2 &&
          field.options.contains('On') &&
          field.options.contains('Off');
      if (isBoolToggle) {
        final enabled = _values[field.key] == 'On';
        return Row(
          children: [
            Expanded(
              child: Text(
                field.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: enabled,
              onChanged: (value) =>
                  setState(() => _values[field.key] = value ? 'On' : 'Off'),
            ),
          ],
        );
      }
      if (field.options.isNotEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              field.label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            AppDropdown<String>(
              isExpanded: true,
              compact: true,
              value: field.options.contains(_values[field.key])
                  ? _values[field.key]
                  : null,
              items: [
                for (final value in field.options)
                  DropdownMenuItem(value: value, child: Text(value)),
              ],
              onChanged: (value) =>
                  setState(() => _values[field.key] = value ?? ''),
            ),
          ],
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: AppTextField(
          initialValue: field.value,
          labelText: field.label,
          compact: !field.multiline,
          minLines: field.multiline ? 3 : 1,
          maxLines: field.multiline ? 6 : 1,
          maxLength: field.maxLength,
          keyboardType: field.number
              ? TextInputType.number
              : (field.multiline
                    ? TextInputType.multiline
                    : TextInputType.text),
          inputFormatters: field.number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          onChanged: (value) => _values[field.key] = value,
          validator: (value) =>
              field.required && (value?.trim().isEmpty ?? true)
              ? 'Enter ${field.label.toLowerCase()}.'
              : null,
        ),
      );
    }

    return PopScope(
      canPop: !_saving,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: cs.error)),
            const SizedBox(height: 12),
          ],
          Flexible(
            child: AbsorbPointer(
              absorbing: _saving,
              child: isDelete
                  ? Text(
                      widget.action.kind == ProfileActionKind.unfavorite
                          ? 'Are you sure you want to remove this from favorites?'
                          : 'Are you sure you want to delete this item?',
                    )
                  : Form(
                      key: _form,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 340 ? 2 : 1;
                          return SingleChildScrollView(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: AppCardGrid.count(
                              crossAxisCount: cols,
                              padding: EdgeInsets.zero,
                              gap: 4,
                              outerRadius: 20,
                              innerRadius: 8,
                              items: [
                                for (final field in widget.action.fields)
                                  AppCardGridItem(
                                    span: field.multiline || field.number
                                        ? cols
                                        : 1,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: buildField(field),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: _saving
                    ? null
                    : () => Navigator.of(context).pop(false),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: _saving
                    ? 'Saving…'
                    : (widget.action.kind == ProfileActionKind.unfavorite
                          ? 'Remove'
                          : (isDelete ? 'Delete' : 'Save')),
                variant: isDelete
                    ? AppButtonVariant.destructive
                    : AppButtonVariant.primary,
                size: AppButtonSize.small,
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
