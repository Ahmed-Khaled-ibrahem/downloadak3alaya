import 'package:material_ui/material_ui.dart';

/// Tells [builder] whether it is inside the visible part of the page, so that
/// animations can pause when nobody sees them.
class OnScreen extends StatefulWidget {
  const OnScreen({super.key, required this.builder, this.onChanged});

  final Widget Function(BuildContext context, bool isVisible) builder;
  final ValueChanged<bool>? onChanged;

  @override
  State<OnScreen> createState() => _OnScreenState();
}

class _OnScreenState extends State<OnScreen> {
  ScrollPosition? _position;
  bool _isVisible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
    // Also runs again when the window is resized.
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final isVisible =
        top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
    if (isVisible == _isVisible) return;
    setState(() => _isVisible = isVisible);
    widget.onChanged?.call(isVisible);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isVisible);
}
