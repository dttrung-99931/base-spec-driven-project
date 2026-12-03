import 'package:flutter/material.dart';

class PinchZoomDetails {
  const PinchZoomDetails({
    required this.scale,
    required this.localFocalPoint,
  });

  /// Distance between the two pointers relative to the pinch start.
  final double scale;

  /// Midpoint of the two pointers, local to the zoomed scroll view.
  final Offset localFocalPoint;
}

typedef PinchZoomBuilder = Widget Function(
  BuildContext context,
  ScrollPhysics physics,
);

/// Scroll offset that keeps the content under [localFocal] in place after the
/// zoomed unit grows from [previousExtent] to [nextExtent].
double zoomAnchoredOffset({
  required double offset,
  required double localFocal,
  required double previousExtent,
  required double nextExtent,
}) {
  if (previousExtent <= 0) return offset;
  final target =
      (offset + localFocal) * (nextExtent / previousExtent) - localFocal;
  return target < 0 ? 0 : target;
}

/// Horizontal day-grid zoom scroll: keep start-aligned columns on screen when
/// the grid is narrower than the viewport (empty pad on the right).
///
/// Plain [zoomAnchoredOffset] treats a focal point in that pad as content and
/// scrolls the real day columns off the left edge — common with a 1-day span
/// fitted into a wide screen.
double dayGridZoomScrollOffset({
  required double offset,
  required double localFocal,
  required double previousDayWidth,
  required double nextDayWidth,
  required int dayCount,
  required double viewportWidth,
}) {
  if (previousDayWidth <= 0 ||
      nextDayWidth <= 0 ||
      dayCount <= 0 ||
      viewportWidth <= 0) {
    return offset < 0 ? 0 : offset;
  }
  final previousGridWidth = dayCount * previousDayWidth;
  final nextGridWidth = dayCount * nextDayWidth;
  // Entire grid fits (before and/or after): stay start-aligned.
  if (previousGridWidth <= viewportWidth || nextGridWidth <= viewportWidth) {
    return 0;
  }
  final target = zoomAnchoredOffset(
    offset: offset,
    localFocal: localFocal,
    previousExtent: previousDayWidth,
    nextExtent: nextDayWidth,
  );
  final maxOffset = nextGridWidth - viewportWidth;
  if (target < 0) return 0;
  if (target > maxOffset) return maxOffset;
  return target;
}

/// Two-finger zoom for a scroll view along [axis].
///
/// Pointers are tracked with a raw [Listener] instead of a scale recognizer:
/// a gesture recognizer here would lose the arena to the scroll view's drag,
/// so the pinch would never start. While two fingers are down the builder gets
/// [NeverScrollableScrollPhysics] so zooming doesn't scroll at the same time.
class PinchZoomDetector extends StatefulWidget {
  const PinchZoomDetector({
    super.key,
    required this.axis,
    required this.onZoomStart,
    required this.onZoomUpdate,
    this.onZoomEnd,
    required this.builder,
    this.minPointerDistance = 32,
  });

  final Axis axis;
  final VoidCallback onZoomStart;
  final ValueChanged<PinchZoomDetails> onZoomUpdate;
  final VoidCallback? onZoomEnd;
  final PinchZoomBuilder builder;

  /// Ignore pinches narrower than this on [axis] so scrolling still works
  /// when two fingers move together across the zoomed direction.
  final double minPointerDistance;

  @override
  State<PinchZoomDetector> createState() => _PinchZoomDetectorState();
}

class _PinchZoomDetectorState extends State<PinchZoomDetector>
    with WidgetsBindingObserver {
  final _pointers = <int, Offset>{};
  double? _startDistance;
  var _pinching = false;

  double get _pointerDistance {
    if (_pointers.length < 2) return 0;
    final positions = _pointers.values.toList();
    final delta = positions[1] - positions[0];
    return switch (widget.axis) {
      Axis.horizontal => delta.dx.abs(),
      Axis.vertical => delta.dy.abs(),
    };
  }

  Offset get _focalPoint {
    final positions = _pointers.values.toList();
    return (positions[0] + positions[1]) / 2;
  }

  void _resetPinch() {
    _pointers.clear();
    _startDistance = null;
    if (!_pinching) return;
    if (mounted) {
      setState(() => _pinching = false);
    } else {
      _pinching = false;
    }
    widget.onZoomEnd?.call();
  }

  void _onPointerDown(PointerDownEvent event) {
    // Modal sheets/dialogs can swallow pointer-ups; drop stale pointers so
    // scroll is never left locked on NeverScrollableScrollPhysics.
    if (_pointers.length >= 2) _resetPinch();
    _pointers[event.pointer] = event.localPosition;
    _startPinchIfPossible();
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.localPosition;
    if (!_pinching) {
      _startPinchIfPossible();
      return;
    }
    final startDistance = _startDistance;
    final distance = _pointerDistance;
    if (startDistance == null || distance <= 0) return;
    widget.onZoomUpdate(
      PinchZoomDetails(
        scale: distance / startDistance,
        localFocalPoint: _focalPoint,
      ),
    );
  }

  void _onPointerEnd(PointerEvent event) {
    _pointers.remove(event.pointer);
    if (_pointers.length >= 2) return;
    _startDistance = null;
    final wasPinching = _pinching;
    if (_pinching && mounted) {
      setState(() => _pinching = false);
    } else {
      _pinching = false;
    }
    if (wasPinching) widget.onZoomEnd?.call();
  }

  void _startPinchIfPossible() {
    if (_pinching || _pointers.length < 2) return;
    final distance = _pointerDistance;
    if (distance < widget.minPointerDistance) return;
    _startDistance = distance;
    widget.onZoomStart();
    setState(() => _pinching = true);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pointers.clear();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _resetPinch();
  }

  @override
  void didChangeMetrics() {
    // Keyboard / sheet insets often mean a route covered this view mid-gesture.
    if (_pinching || _pointers.isNotEmpty) _resetPinch();
  }

  @override
  Widget build(BuildContext context) {
    final routeIsCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    if (!routeIsCurrent && (_pinching || _pointers.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resetPinch();
      });
    }

    return Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerEnd,
      onPointerCancel: _onPointerEnd,
      child: widget.builder(
        context,
        // Always pass an explicit physics instance so unlocking never leaves
        // a stale NeverScrollableScrollPhysics on the Scrollable.
        _pinching
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(),
      ),
    );
  }
}
