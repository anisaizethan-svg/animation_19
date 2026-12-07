import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum AnimationMode { rotation, simultaneous, staggered }

const animationMode = AnimationMode.staggered;

// Try Curves.linear, Curves.easeIn, Curves.easeOut, or Curves.easeInOut
// here to compare how each curve changes the timing of the rotation.
const _rotationCurve = Curves.bounceOut;

// Enable in a debug build to play backwards once before the looping demo.
const _demoControllerCommands = false;

class AnimationPage extends StatelessWidget {
  const AnimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: AnimationWidget(mode: animationMode),
    );
  }
}

class AnimationWidget extends StatefulWidget {
  const AnimationWidget({super.key, required this.mode});

  final AnimationMode mode;

  @override
  State<AnimationWidget> createState() => _AnimationWidgetState();
}

class _AnimationWidgetState extends State<AnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    if (kDebugMode) {
      controller.addListener(_logProgress);
      controller.addStatusListener(_logStatus);
    }
    _play();
  }

  Future<void> _play() async {
    try {
      await controller.forward().orCancel;
      if (kDebugMode && _demoControllerCommands) {
        await controller.reverse().orCancel;
        controller.stop();
        controller.reset();
      }
      if (mounted) {
        controller.repeat();
      }
    } on TickerCanceled {
      // Disposing the controller cancels the pending animation.
    }
  }

  int? _lastLoggedPercent;

  void _logProgress() {
    final percent = (controller.value * 10).floor() * 10;
    if (percent != _lastLoggedPercent) {
      _lastLoggedPercent = percent;
      debugPrint('Animation progress: $percent%');
    }
  }

  void _logStatus(AnimationStatus status) {
    final label = switch (status) {
      AnimationStatus.forward => 'forward',
      AnimationStatus.reverse => 'reverse',
      AnimationStatus.completed => 'completed',
      AnimationStatus.dismissed => 'dismissed',
    };
    debugPrint('Animation status: $label');
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: _AnimationEffects(
          key: ValueKey(widget.mode),
          controller: controller,
          mode: widget.mode,
          viewport: constraints.biggest,
        ),
      ),
    );
  }
}

class _AnimationEffects extends StatefulWidget {
  const _AnimationEffects({
    super.key,
    required this.controller,
    required this.mode,
    required this.viewport,
  });

  final AnimationController controller;
  final AnimationMode mode;
  final Size viewport;

  @override
  State<_AnimationEffects> createState() => _AnimationEffectsState();
}

class _AnimationEffectsState extends State<_AnimationEffects> {
  late final CurvedAnimation rotationTiming;
  late final Animation<double> rotation;
  late final Animation<double> opacity;
  late final Animation<double> moveDown;
  late final Animation<double> scale;

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    final staggered = widget.mode == AnimationMode.staggered;
    rotationTiming = CurvedAnimation(
      parent: controller,
      curve: staggered
          ? const Interval(0.0, 0.3, curve: _rotationCurve)
          : _rotationCurve,
    );
    rotation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(rotationTiming);
    opacity = Tween<double>(begin: 0.1, end: 1.0).animate(
      staggered
          ? controller.drive(CurveTween(curve: const Interval(0.3, 0.5)))
          : controller,
    );
    moveDown = Tween<double>(begin: 0.0, end: 200.0).animate(
      staggered
          ? controller.drive(CurveTween(curve: const Interval(0.5, 0.8)))
          : controller,
    );
    scale = Tween<double>(begin: 0.5, end: 1.0).animate(
      staggered
          ? controller.drive(CurveTween(curve: const Interval(0.8, 1.0)))
          : controller,
    );
  }

  @override
  void dispose() {
    rotationTiming.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rotationOnly = widget.mode == AnimationMode.rotation;
    return AnimatedBuilder(
      animation: widget.controller,
      child: const _MyContainer(),
      builder: (context, child) {
        final angle = rotation.value;
        final halfExtent =
            _MyContainer.side /
            2 *
            (math.cos(angle).abs() + math.sin(angle).abs());
        final halfViewport = widget.viewport.shortestSide / 2;
        final fittedScale = math.min(
          rotationOnly ? 1.0 : scale.value,
          halfViewport / halfExtent,
        );
        final maxTravel = math.max(
          0.0,
          widget.viewport.height / 2 - halfExtent * fittedScale,
        );
        return Transform.translate(
          offset: Offset(
            0,
            rotationOnly ? 0 : math.min(moveDown.value, maxTravel),
          ),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scale: fittedScale,
              child: Opacity(
                opacity: rotationOnly ? 1 : opacity.value,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MyContainer extends StatelessWidget {
  const _MyContainer();

  static const side = 100.0;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: side,
      child: ColoredBox(color: Colors.orange),
    );
  }
}
