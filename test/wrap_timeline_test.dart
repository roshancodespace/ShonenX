import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/insights/insights_summary.dart';
import 'package:shonenx/features/insights/presentation/wrap_timeline.dart';

void main() {
  test('automatic and manual transitions preserve motion and queue skips', () {
    final timeline = WrapTimeline([
      WrapScene.opening,
      WrapScene.time,
      WrapScene.favourites,
      WrapScene.finale,
    ]);
    addTearDown(timeline.dispose);

    timeline.advance(.5);
    timeline.goTo(1);
    expect(timeline.index, 0);
    timeline.advance(WrapTimeline.transitionSeconds);
    expect(timeline.index, 1);
    expect(timeline.previous, WrapScene.opening);
    expect(timeline.transition, 0);

    timeline.advance(.4);
    final phase = timeline.phase;
    final transition = timeline.transition;
    timeline.pause();
    timeline.advance(2);
    expect(timeline.phase, phase);
    expect(timeline.transition, transition);

    timeline.goTo(2);
    timeline.advance(WrapTimeline.transitionSeconds);
    expect(timeline.scene, WrapScene.favourites);
    expect(timeline.previous, WrapScene.time);
    expect(timeline.phase, greaterThan(phase));
    timeline.advance(WrapTimeline.transitionSeconds);
    expect(timeline.transition, 1);
    expect(timeline.moving, isFalse);

    timeline.toggle();
    timeline.advance(WrapScene.favourites.seconds.toDouble());
    expect(timeline.scene, WrapScene.finale);
    timeline.advance(WrapScene.finale.seconds.toDouble());
    expect(timeline.playing, isFalse);
    timeline.replay();
    expect(timeline.scene, WrapScene.opening);
    expect(timeline.transition, 0);
  });

  test('reduced motion is manual and does not run the ticker', () {
    final timeline = WrapTimeline([WrapScene.opening, WrapScene.finale]);
    addTearDown(timeline.dispose);

    timeline.setReducedMotion(true);
    timeline.goTo(1);
    expect(timeline.scene, WrapScene.finale);
    expect(timeline.transition, 1);
    expect(timeline.reveal, 1);
    expect(timeline.moving, isFalse);
    timeline.replay();
    expect(timeline.scene, WrapScene.opening);
    expect(timeline.moving, isFalse);
  });
}
