import 'package:flutter/widgets.dart';
import 'package:wristband/wristband.dart';

import 'src/items.dart';

void main() => runApp(const GalleryApp());

/// Every component and every screen of the design, by day and by night.
class GalleryApp extends StatefulWidget {
  const GalleryApp({this.start, super.key});

  /// The item to open first. Null reads `?item=` from the address on the web.
  final String? start;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late WbMode _mode = Uri.base.queryParameters['mode'] == 'night'
      ? WbMode.night
      : WbMode.day;
  late GalleryItem? _item = galleryItems
      .where(
        (i) => i.name == (widget.start ?? Uri.base.queryParameters['item']),
      )
      .firstOrNull;

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'wristband',
    color: WbColors.day.accent,
    debugShowCheckedModeBanner: false,
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    builder: (context, child) => WbTheme(mode: _mode, child: child!),
    home: Builder(builder: _home),
  );

  Widget _home(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final item = _item ?? (wide ? galleryItems.first : null);
    final list = _List(
      mode: _mode,
      item: item,
      onMode: (m) => setState(() => _mode = m),
      onItem: (i) => setState(() => _item = i),
    );
    return PopScope(
      canPop: wide || _item == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _item = null);
      },
      child: ColoredBox(
        color: WbTheme.of(context).canvas,
        child: SafeArea(
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 320, child: list),
                    Expanded(child: _Stage(item!)),
                  ],
                )
              : item == null
              ? list
              : _Stage(item, onBack: () => setState(() => _item = null)),
        ),
      ),
    );
  }
}

/// The names, in windows, with the Day and Night switch on top.
class _List extends StatefulWidget {
  const _List({
    required this.mode,
    required this.item,
    required this.onMode,
    required this.onItem,
  });

  final WbMode mode;
  final GalleryItem? item;
  final ValueChanged<WbMode> onMode;
  final ValueChanged<GalleryItem> onItem;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  final WbScrollController _scroll = WbScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<GalleryItem>>{};
    for (final i in galleryItems) {
      (groups[i.group] ??= []).add(i);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WbAppBar(),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(WbSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: WbSpace.s4,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: WbSegmented<WbMode>(
                    label: 'Colours',
                    value: widget.mode,
                    onChanged: widget.onMode,
                    options: const [
                      WbOption(WbMode.day, 'Day'),
                      WbOption(WbMode.night, 'Night'),
                    ],
                  ),
                ),
                for (final MapEntry(key: name, value: items) in groups.entries)
                  WbWindow(
                    title: name,
                    flush: true,
                    child: Column(
                      children: [
                        for (final i in items)
                          WbListRow(
                            title: i.name.startsWith('screen-')
                                ? i.name.substring(7).replaceAll('-', ' ')
                                : i.name,
                            selected: i == widget.item,
                            divider: i != items.last,
                            chevron: true,
                            onTap: () => widget.onItem(i),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One item with the sample data of the approved design.
class _Stage extends StatefulWidget {
  _Stage(this.item, {this.onBack}) : super(key: ValueKey(item.name));

  final GalleryItem item;
  final VoidCallback? onBack;

  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  final WbScrollController _scroll = WbScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WbAppBar(
        title: widget.item.group,
        leading: widget.onBack == null
            ? null
            : WbIconButton(
                WbIcons.arrowLeft,
                label: 'Back',
                onPressed: widget.onBack,
              ),
      ),
      Expanded(
        child: SingleChildScrollView(
          controller: _scroll,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              // A phone has a frame around it.
              padding: EdgeInsets.all(
                widget.item.name.startsWith('screen-') ? WbSpace.s4 : 0,
              ),
              child: Builder(builder: widget.item.build),
            ),
          ),
        ),
      ),
    ],
  );
}
