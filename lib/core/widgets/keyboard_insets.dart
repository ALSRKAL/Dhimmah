import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The keyboard's height, as every page and sheet under the navigator reads it.
///
/// Two things the raw figure gets wrong, put right once here:
///
/// * **It can be negative.** On iOS the engine works the height out from the
///   keyboard's own spring, with no lower bound, so while the keyboard goes
///   away it can pass a little below zero for a frame. Every sheet and form
///   pads itself by that height, and negative padding fails an assertion
///   half-way through layout: picking a currency with the keyboard up left the
///   whole screen an error in a debug build.
/// * **It leaves out the bar on top of the keyboard.** The «تم» bar of an
///   amount field sits on the keys, and a pinned Save button only cleared the
///   keys — so the bar covered it. A bar counts as keyboard, as it does in a
///   native iOS app; see [KeyboardInsetsState.raise].
class KeyboardInsets extends StatefulWidget {
  const KeyboardInsets({required this.child, super.key});

  final Widget child;

  static KeyboardInsetsState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<KeyboardInsetsState>();

  @override
  State<KeyboardInsets> createState() => KeyboardInsetsState();
}

class KeyboardInsetsState extends State<KeyboardInsets> {
  Object? _owner;
  double _barHeight = 0;

  /// Counts [owner]'s bar of [height] as part of the keyboard.
  void raise(Object owner, double height) {
    if (_owner == owner && _barHeight == height) return;
    setState(() {
      _owner = owner;
      _barHeight = height;
    });
  }

  /// Takes [owner]'s bar away. Nothing happens when another field has put its
  /// own up since: focus moving between two amount fields tells the new one
  /// first.
  void lower(Object owner) {
    if (_owner != owner) return;
    _owner = null;
    _barHeight = 0;
    // A field can go while the tree is being taken apart, when nothing may be
    // marked for a rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final EdgeInsets insets = media.viewInsets;
    return MediaQuery(
      data: insets.isNonNegative && _barHeight == 0
          ? media
          : media.copyWith(
              viewInsets: EdgeInsets.fromLTRB(
                math.max(0, insets.left),
                math.max(0, insets.top),
                math.max(0, insets.right),
                math.max(0, insets.bottom) + _barHeight,
              ),
            ),
      child: widget.child,
    );
  }
}
