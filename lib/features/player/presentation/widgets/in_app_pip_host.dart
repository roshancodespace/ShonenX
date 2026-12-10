import 'package:draggable_panel/draggable_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Manages the global in-app Picture-in-Picture [DraggablePanel] state.
class InAppPipManager extends ChangeNotifier {
  InAppPipManager._();

  static final InAppPipManager instance = InAppPipManager._();

  final DraggablePanelController panelController = DraggablePanelController(
    initiallyHidden: true,
  );

  Widget? _content;
  Widget? get content => _content;

  bool get isVisible =>
      _content != null && panelController.phase != PanelPhase.hidden;

  void show(Widget child) {
    _content = child;
    panelController.show();
    notifyListeners();
  }

  void hide() {
    panelController.hide();
    _content = null;
    notifyListeners();
  }
}

/// Hosts the floating in-app PiP [DraggablePanel] above [child].
class InAppPipHost extends StatelessWidget {
  final Widget child;

  const InAppPipHost({super.key, required this.child});

  static const _behavior = PanelBehavior(
    draggable: true,
    tapToExpand: false,
    stashable: true,
    collapsible: true,
    collapseOnTapOutside: false,
    stashOnTapOutside: false,
    idleStashDelay: null,
    snapPolicy: PanelSnapPolicy.corners,
  );

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width > 700;
    final collapsedSize = isWide ? const Size(320, 180) : const Size(210, 120);

    return ListenableBuilder(
      listenable: InAppPipManager.instance,
      child: child,
      builder: (context, appChild) {
        final manager = InAppPipManager.instance;
        return DraggablePanel(
          controller: manager.panelController,
          visible: manager.isVisible,
          behavior: _behavior,
          theme: DraggablePanelThemeData(
            collapsedSize: collapsedSize,
            surfaceColor: Colors.black,
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            clipBehavior: Clip.antiAlias,
          ),
          collapsedBuilder: (context, status) {
            if (status.phase == PanelPhase.hidden) {
              return const SizedBox.shrink();
            }
            return manager.content ?? const SizedBox.shrink();
          },
          expandedBuilder: (_, _) => const SizedBox.shrink(),
          child: appChild,
        );
      },
    );
  }
}
