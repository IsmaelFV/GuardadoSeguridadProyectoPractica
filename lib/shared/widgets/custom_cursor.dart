import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../utils/cursor_util.dart';

class CustomCursorWrapper extends ConsumerStatefulWidget {
  const CustomCursorWrapper({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CustomCursorWrapper> createState() =>
      _CustomCursorWrapperState();
}

class _CustomCursorWrapperState extends ConsumerState<CustomCursorWrapper> {
  Offset _pointer = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = ref.watch(customCursorEnabledProvider);
    setWebCursorState(isEnabled);

    if (!isEnabled) {
      return MouseRegion(cursor: MouseCursor.defer, child: widget.child);
    }

    final Brightness brightness = Theme.of(context).brightness;
    final Color color = brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return MouseRegion(
      cursor: SystemMouseCursors.none,
      onHover: (event) => setState(() => _pointer = event.position),
      child: Listener(
        onPointerHover: (event) => setState(() => _pointer = event.position),
        onPointerMove: (event) => setState(() => _pointer = event.position),
        child: Stack(
          children: <Widget>[
            widget.child,
            Positioned(
              left: _pointer.dx - 6,
              top: _pointer.dy - 6,
              child: IgnorePointer(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
