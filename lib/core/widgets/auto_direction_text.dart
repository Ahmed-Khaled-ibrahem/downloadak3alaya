import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

/// The direction of the first letter in [text]. Null when there is none, for
/// example in "1917".
TextDirection? directionOf(String text) {
  if (Bidi.startsWithLtr(text)) return TextDirection.ltr;
  if (Bidi.startsWithRtl(text)) return TextDirection.rtl;
  return null;
}

/// Text from the catalogue, which can be in another language than the app.
///
/// "12 Monkeys" would read "Monkeys 12" with the direction of the Arabic app.
/// The text keeps its own direction, but is aligned like the text around it.
class AutoDirectionText extends StatelessWidget {
  const AutoDirectionText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final ambient = Directionality.of(context);
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: directionOf(text) ?? ambient,
      textAlign: ambient == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
    );
  }
}
