# custom_animation

This Flutter project covers lessons 19.1–19.5 of the animation section. A
100 × 100 logical pixel orange square starts at the center of a white screen.
The animation starts automatically and repeats every four seconds.

## Animation features

- A single `AnimationController` drives the selected mode. Its state owns the
  ticker and disposes the controller when the widget is removed.
- `Tween<double>` maps controller progress to an angle, opacity, downward
  offset, or scale. `CurvedAnimation` applies `Curves.bounceOut` to the
  rotation. The source lists four alternative curves for comparison.
- `AnimatedBuilder` updates the transforms and opacity each frame while
  reusing the square widget. The rendered size and downward offset adapt to
  the available space so the square stays visible in small viewports.
- Debug builds log progress and animation status. Set
  `_demoControllerCommands` to `true` to see the controller play forward,
  reverse, stop, reset, and then repeat.

## Choose a mode

In `lib/pages/animation_page.dart`, set the `animationMode` constant and perform
a hot restart.

| Mode | Behavior |
| --- | --- |
| `AnimationMode.rotation` | Rotates the square through 360° at the center. |
| `AnimationMode.simultaneous` | Rotates the square while opacity rises from 0.1 to 1.0, downward offset rises from 0 to 200, and scale grows from 0.5 to 1.0. |
| `AnimationMode.staggered` (default) | Uses `Interval` to rotate during 0.0–0.3, change opacity during 0.3–0.5, move down during 0.5–0.8, and scale during 0.8–1.0 of the same cycle. |

## Run and test

```sh
flutter pub get
flutter run
dart format .
flutter analyze
flutter test
```
