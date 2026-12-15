part of 'profile_screen.dart';

class _LocalProfileEditor extends StatefulWidget {
  const _LocalProfileEditor({
    this.profile,
    required this.onSave,
    required this.onCancel,
  });
  final TrackerProfile? profile;
  final ValueChanged<TrackerProfile> onSave;
  final VoidCallback onCancel;

  @override
  State<_LocalProfileEditor> createState() => _LocalProfileEditorState();
}

class _LocalProfileEditorState extends State<_LocalProfileEditor> {
  late final _name = TextEditingController(text: widget.profile?.username);
  late final _bio = TextEditingController(text: widget.profile?.bio);
  late String? _avatar = widget.profile?.avatarUrl;
  late String? _banner = widget.profile?.bannerUrl;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pick(bool banner) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = result?.files.single.path;
    if (mounted && path != null) _setImage(banner, path);
  }

  Future<void> _paste(bool banner) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final value = data?.text?.trim() ?? '';
    final uri = Uri.tryParse(value);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      _setImage(banner, value);
    } else {
      AppSnackbar.error(context, 'Copy an image URL first.');
    }
  }

  void _setImage(bool banner, String? value) => setState(() {
    if (banner) {
      _banner = value;
    } else {
      _avatar = value;
    }
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: TrackerProfileEditForm(
      trackerType: TrackerType.local,
      nameController: _name,
      bioController: _bio,
      avatarPath: _avatar,
      bannerPath: _banner,
      onPickAvatarFile: () => _pick(false),
      onPasteAvatarUrl: () => _paste(false),
      onRemoveAvatar: () => _setImage(false, null),
      onPickBannerFile: () => _pick(true),
      onPasteBannerUrl: () => _paste(true),
      onRemoveBanner: () => _setImage(true, null),
      onCancel: widget.onCancel,
      onSave: () => widget.onSave(
        TrackerProfile.fromMap({
          ...?widget.profile?.toMap(),
          'id': widget.profile?.id ?? 'local',
          'username': _name.text.trim().isEmpty ? 'Guest' : _name.text.trim(),
          'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
          'avatarUrl': _avatar,
          'bannerUrl': _banner,
        }),
      ),
    ),
  );
}
