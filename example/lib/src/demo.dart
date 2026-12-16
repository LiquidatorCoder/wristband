import 'package:flutter/widgets.dart';

/// Things side by side, 16px apart.
Widget demoRow(List<Widget> children) => Padding(
  padding: const EdgeInsets.all(16),
  child: Wrap(
    spacing: 16,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  ),
);

/// Things under each other, as wide as a phone.
Widget demoColumn(List<Widget> children, {double padding = 16}) => Align(
  alignment: Alignment.topLeft,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 392),
    child: Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: children,
      ),
    ),
  ),
);

/// As many columns of at least 300px as fit.
Widget demoGrid(List<Widget> children) => LayoutBuilder(
  builder: (context, box) {
    final n = ((box.maxWidth - 32 + 16) / 316).floor().clamp(1, 9);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          for (var i = 0; i < children.length; i += n)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                for (var k = i; k < i + n; k++)
                  Expanded(
                    child: k < children.length
                        ? children[k]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
        ],
      ),
    );
  },
);

/// One thing at each end of a line, or under each other when they do not fit.
Widget between(Widget start, Widget end) => SizedBox(
  width: double.infinity,
  child: Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [start, end],
  ),
);

/// Keeps one value, so a component can be tried out.
class Live<T> extends StatefulWidget {
  const Live(this.start, this.builder, {super.key});

  final T start;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late T _value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}
