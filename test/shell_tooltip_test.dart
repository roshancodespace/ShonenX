import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  testWidgets('a tooltip can appear over the shell bar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);

    const barKey = ValueKey('shell bar');
    container
        .read(navBarProvider.notifier)
        .replace(
          const ColoredBox(
            key: barKey,
            color: Colors.black,
            child: SizedBox(width: double.infinity, height: 64),
          ),
        );

    final tooltipKey = GlobalKey<TooltipState>();
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigation) => navigation,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => ShellBranchPage(
                    index: 0,
                    child: Center(
                      child: Tooltip(
                        key: tooltipKey,
                        message: 'Edge tooltip',
                        triggerMode: TooltipTriggerMode.manual,
                        ignorePointer: false,
                        positionDelegate: (geometry) => Offset(
                          geometry.target.dx,
                          geometry.overlaySize.height - 48,
                        ),
                        child: const Icon(Icons.info_outline),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(tooltipKey.currentState!.ensureTooltipVisible(), isTrue);
    await tester.pumpAndSettle();

    final tooltip = find.text('Edge tooltip');
    expect(
      tester.getRect(find.byKey(barKey)).contains(tester.getCenter(tooltip)),
      isTrue,
    );
    expect(tooltip.hitTestable(), findsOneWidget);
  });
}
