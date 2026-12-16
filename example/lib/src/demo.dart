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
Widget demoColumn(List<Widget> children) => Align(
  alignment: Alignment.topLeft,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 392),
    child: Padding(
      padding: const EdgeInsets.all(16),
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
