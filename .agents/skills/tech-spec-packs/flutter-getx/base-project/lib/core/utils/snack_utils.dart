import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_getx_base/core/constants/colors.dart';

OverlayEntry? _toastEntry;

/// Shows a short toast above all UI (including dialogs) via the root navigator
/// [Overlay]. Prefer [Get.key] overlay — do not look up Overlay from
/// [Get.overlayContext] (that context is already inside the overlay tree).
void showAppToast(
  String message, {
  BuildContext? context,
  Duration duration = const Duration(seconds: 4),
  bool isError = true,
}) {
  final overlay = _resolveRootOverlay(context);
  if (overlay == null) return;

  _toastEntry?.remove();
  _toastEntry = null;

  late final OverlayEntry entry;
  void dismiss() {
    if (_toastEntry != entry) return;
    entry.remove();
    _toastEntry = null;
  }

  entry = OverlayEntry(
    builder: (context) {
      final top = 16 + MediaQuery.paddingOf(context).top;
      return Positioned(
        left: 16,
        right: 16,
        top: top,
        child: _SwipeToast(
          message: message,
          isError: isError,
          onDismiss: dismiss,
        ),
      );
    },
  );

  overlay.insert(entry);
  _toastEntry = entry;

  Future<void>.delayed(duration, dismiss);
}

OverlayState? _resolveRootOverlay(BuildContext? context) {
  final fromGet = Get.key.currentState?.overlay;
  if (fromGet != null) return fromGet;

  for (final ctx in [context, Get.context]) {
    if (ctx == null || !ctx.mounted) continue;
    final navigator = Navigator.maybeOf(ctx, rootNavigator: true);
    if (navigator?.overlay != null) return navigator!.overlay;
  }
  return null;
}

Future<void> showSnackbar(String message, {String title = 'Thông báo'}) async {
  showAppToast(message.isEmpty ? title : message);
}

void commingSoon() {
  showSnackbar('Tính năng đang được phát triển');
}

/// Toast card that follows a drag and leaves when the swipe is far enough.
class _SwipeToast extends StatefulWidget {
  const _SwipeToast({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  State<_SwipeToast> createState() => _SwipeToastState();
}

class _SwipeToastState extends State<_SwipeToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset _drag = Offset.zero;
  Animation<Offset>? _slide;
  var _dismissed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    )..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset get _offset => _slide?.value ?? _drag;

  void _onPanUpdate(DragUpdateDetails details) {
    if (_dismissed || _controller.isAnimating) return;
    setState(() => _drag += details.delta);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dismissed || _controller.isAnimating) return;
    final speed = details.velocity.pixelsPerSecond;
    final dismiss = _drag.distance > 48 || speed.distance > 700;
    if (!dismiss) {
      _animateTo(Offset.zero, remove: false);
      return;
    }
    final direction = _drag.distance > 8 ? _drag : speed;
    final away = direction.distance == 0
        ? const Offset(1, 0)
        : direction / direction.distance;
    _animateTo(away * 480, remove: true);
  }

  void _animateTo(Offset target, {required bool remove}) {
    final begin = _offset;
    _slide = Tween<Offset>(begin: begin, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      if (remove) {
        _dismissed = true;
        widget.onDismiss();
        return;
      }
      setState(() {
        _drag = Offset.zero;
        _slide = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final offset = _offset;
    final opacity = (1 - offset.distance / 160).clamp(0.0, 1.0);
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: offset,
          child: Material(
            color: Colors.transparent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.isError ? AppColors.error : AppColors.slate800,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Text(
                  widget.message,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
