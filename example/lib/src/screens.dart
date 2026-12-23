import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:wristband/wristband.dart';

import 'demo.dart';
import 'samples.dart';

void _nothing() {}

/// The phone around every screen: 360 by 760, with a status bar.
class Phone extends StatelessWidget {
  const Phone({
    required this.children,
    this.bar,
    this.time = '23:48',
    this.over,
    this.tight = false,
    super.key,
  });

  /// The app bar and the page. They scroll together.
  final List<Widget> children;

  /// The bar at the bottom.
  final Widget? bar;

  final String time;

  /// Something that covers the page, such as a sheet.
  final Widget? over;

  /// Whether the page is longer than the phone. The web design then takes 1px
  /// off the app bar, so the pictures show it 60 instead of 61px high.
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final c = WbTheme.of(context);
    Widget page = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context)
          .copyWith(scrollbars: false, overscroll: false),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (tight && MediaQuery.textScalerOf(context).scale(16) <= 16)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 60),
                child: children.first,
              )
            else
              children.first,
            ...children.skip(1),
          ],
        ),
      ),
    );
    if (over != null) {
      page = Stack(fit: StackFit.expand, children: [page, over!]);
    }
    return SizedBox(
      width: 360,
      height: 760,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: -6,
            top: -6,
            right: -6,
            bottom: -6,
            child: WbBox(
              style: WbBoxStyle(
                color: WbInk.stage,
                radius: BorderRadius.all(Radius.circular(38)),
              ),
            ),
          ),
          Positioned.fill(
            child: WbBox(
              style: WbBoxStyle(
                color: c.canvas,
                lines: WbLines.all(WbLine(c.outline)),
                radius: const BorderRadius.all(Radius.circular(32)),
                clip: true,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: WbBox(
                      style: WbBoxStyle(color: c.surface),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        spacing: 4,
                        children: [
                          Expanded(child: WbText(time, type: WbType.label14)),
                          const WbIcon(WbIcons.cellularSignal3, size: 20),
                          const WbIcon(WbIcons.batteryFull, size: 20),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: page),
                  ?bar,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The space around and between the windows on a page.
Widget _page(
  List<Widget> children, {
  double gap = 16,
  EdgeInsets padding = const EdgeInsets.all(16),
}) => Padding(
  padding: padding,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: children,
  ),
);

Widget _caption(String text) => Builder(
  builder: (context) =>
      WbText(text, type: WbType.label14, color: WbTheme.of(context).inkMuted),
);

Widget _note(String text) =>
    WbText(text, type: WbType.note, wrap: WbWrap.pretty);

Widget _icon(WbIcons icon, String label) =>
    WbIconButton(icon, label: label, onPressed: _nothing);

final Widget _back = _icon(WbIcons.arrowLeft, 'Back');

Widget _tabs(String active, {bool quiet = false}) => Live(
  active,
  (tab, set) =>
      WbTabBar(active: tab, onChanged: set, onLog: _nothing, quiet: quiet),
);

Widget _check(String label, {bool ticked = false}) => Live(
  ticked,
  (on, set) => Align(
    alignment: Alignment.centerLeft,
    child: WbCheckbox(label: label, value: on, onChanged: set),
  ),
);

Widget _night(
  String name,
  String when,
  WbBandData band,
  String note,
  WbScene scene,
  String seed, {
  bool liked = false,
}) => Live(
  liked,
  (on, set) => WbNightCard(
    name: name,
    handle: '@${name.toLowerCase()}',
    when: when,
    liked: on,
    onLike: () => set(!on),
    onReply: _nothing,
    band: band,
    note: note,
    scene: scene,
    seed: seed,
  ),
);

final Widget _teosNight = _night(
  'Teo',
  '3 Dec',
  Samples.dev,
  'He forgot the ending and it was better.',
  WbScene.stool,
  'b',
);

/// The feed: a stack of nights, two to a screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('home'),
    children: [
      WbAppBar(trailing: _icon(WbIcons.notification, 'Notifications')),
      _page([
        _night(
          'Noor',
          'last night',
          Samples.lanterns,
          'Cried at the second song. Would cry again.',
          WbScene.hands,
          'a',
          liked: true,
        ),
        _teosNight,
        _night(
          'Imogen',
          '20 Nov',
          Samples.understudies,
          'The understudy stole it.',
          WbScene.seats,
          'c',
        ),
      ]),
    ],
  );
}

/// One show, with the act as the loudest thing on it.
class ShowScreen extends StatelessWidget {
  const ShowScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('explore', quiet: true),
    children: [
      WbAppBar(
        leading: _back,
        title: 'Show',
        trailing: _icon(WbIcons.upload, 'Share'),
      ),
      _page([
        const WbStageFrame(
          big: true,
          title: 'Paper Lanterns',
          tags: ['SAT 12 DEC', 'MUSIC'],
          foot: 'DOORS 19:00 · HARBOUR ROOMS',
          child: WbDitherPhoto(
            height: 170,
            scene: WbScene.stage,
            seed: 'show',
            alt: 'Band on stage',
          ),
        ),
        Row(
          spacing: 8,
          children: [
            const Expanded(
              child: WbButton(
                'I went',
                variant: WbButtonVariant.primary,
                icon: WbIcons.check,
                block: true,
                onPressed: _nothing,
              ),
            ),
            _icon(WbIcons.bookmark, 'Add to list'),
            _icon(WbIcons.map, 'Harbour Rooms on the map'),
          ],
        ),
        const WbWindow(
          title: 'The verdict',
          child: WbRatingBars(average: '4.3', counts: Samples.ratings),
        ),
        const WbWindow(
          title: 'Who was there',
          child: WbAvatarRow(
            handles: ['@noor', '@teo', '@imogen', '@kaz'],
            total: 131,
          ),
        ),
      ]),
    ],
  );
}

/// The log form: the band itself, on a slip.
class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    children: [
      WbAppBar(
        leading: _icon(WbIcons.close, 'Close'),
        title: 'Log a night',
        trailing: _icon(WbIcons.camera, 'Add a photo'),
      ),
      _page([
        WbSlip(
          band: Samples.lanternsFull.withoutRating(),
          children: [
            Live(
              4.5,
              (stars, set) => between(
                WbStarRating(value: stars, size: 36, onChanged: set),
                WbText(stars.toStringAsFixed(1), type: WbType.pixel32),
              ),
            ),
            const WbField(
              style: WbFieldStyle.area,
              label: 'What happened',
              value: 'Cried at the second song. Would cry again.',
            ),
            const WbField(label: 'With', value: 'Teo, Imogen'),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _check('Show this on my profile', ticked: true),
            _check('Show the real photo on its page'),
          ],
        ),
        const WbButton(
          'Print my band',
          variant: WbButtonVariant.primary,
          block: true,
          onPressed: _nothing,
        ),
      ]),
    ],
  );
}

/// The printed band on its share card.
class PrintedScreen extends StatelessWidget {
  const PrintedScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    time: '23:49',
    children: [
      WbAppBar(title: 'Band 0027', trailing: _icon(WbIcons.close, 'Close')),
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: SizedBox(
          height: 494,
          child: OverflowBox(
            minWidth: 360,
            maxWidth: 360,
            minHeight: 640,
            maxHeight: 640,
            alignment: Alignment.topCenter,
            child: Transform.scale(
              scale: 0.76,
              alignment: Alignment.topCenter,
              child: WbShareCard(
                scene: WbScene.hands,
                band: Samples.lanternsFull,
                note: 'Cried at the second song. Would cry again.',
                handle: '@noor',
              ),
            ),
          ),
        ),
      ),
      _page(gap: 12, const [
        WbButton(
          'Share to Story',
          variant: WbButtonVariant.primary,
          icon: WbIcons.upload,
          block: true,
          onPressed: _nothing,
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: WbButton(
                'Save image',
                icon: WbIcons.download,
                block: true,
                onPressed: _nothing,
              ),
            ),
            Expanded(child: WbButton('Done', block: true, onPressed: _nothing)),
          ],
        ),
      ]),
    ],
  );
}

/// A profile: the pass, the counts and the stack of bands.
class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('you'),
    children: [
      WbAppBar(title: 'You', trailing: _icon(WbIcons.sliders, 'Settings')),
      _page(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), const [
        Row(
          spacing: 24,
          children: [
            WbPass(
              small: true,
              name: 'Noor Haddad',
              handle: '@noor',
              home: 'Lisbon',
              serial: '004127',
            ),
            Flexible(
              child: WbStats(stacked: true, [
                ('27', 'this year'),
                ('112', 'all time'),
                ('41', 'venues'),
              ]),
            ),
          ],
        ),
        WbWindow(
          title: 'Bands',
          flush: true,
          child: WbBandStack(
            bands: [
              Samples.marigold,
              Samples.lanterns,
              Samples.dev,
              Samples.understudies,
              Samples.kite,
              Samples.salt,
            ],
          ),
        ),
      ]),
    ],
  );
}

/// A year of nights as a disk map.
class YearScreen extends StatelessWidget {
  const YearScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    bar: _tabs('you'),
    children: [
      WbAppBar(leading: _back, title: '2026'),
      _page([
        between(
          const WbText('27 nights', type: WbType.pixel48),
          const WbSprite(WbSprites.band, size: 64),
        ),
        Live(
          'Year',
          (range, set) => Align(
            alignment: Alignment.centerLeft,
            child: WbSegmented(
              label: 'Range',
              value: range,
              onChanged: set,
              options: const [
                WbOption('Month', 'Month'),
                WbOption('Year', 'Year'),
                WbOption('All', 'All'),
              ],
            ),
          ),
        ),
        const WbWindow(
          title: '2026.DSK',
          child: WbYearGrid(year: 2026, nights: Samples.year),
        ),
        const WbWindow(
          title: 'Most seen',
          flush: true,
          child: Column(
            children: [
              WbListRow(
                title: 'Paper Lanterns',
                sub: 'Lisbon, Porto, Cork',
                value: '4x',
                leading: WbSprite(WbSprites.disc),
                onTap: _nothing,
              ),
              WbListRow(
                title: 'Harbour Rooms',
                sub: 'Lisbon',
                value: '9x',
                leading: WbSprite(WbSprites.home),
                divider: false,
                onTap: _nothing,
              ),
            ],
          ),
        ),
      ]),
    ],
  );
}

/// First open. It shows a real band before it asks for anything.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    time: '19:02',
    children: [
      const WbAppBar(),
      Stack(
        children: [
          _page(const [
            WbDitherPhoto(
              height: 190,
              scene: WbScene.booth,
              seed: 'welcome',
              alt: 'Someone behind the decks in front of a crowd',
            ),
          ]),
          // The band lies over the foot of the photo and off the right edge.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 172, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRect(
                  clipper: const _PageEdge(),
                  child: _Wider(
                    by: 24,
                    child: WbBand(Samples.lanternsFull, large: true),
                  ),
                ),
                const SizedBox(height: 24),
                const WbText('Log a night, get a band', type: WbType.pixel32),
                const SizedBox(height: 16),
                _note(
                  'Rate the show, say what happened, and keep the band. See '
                  'where your friends went without you.',
                ),
                const SizedBox(height: 24),
                const WbButton(
                  'Make my pass',
                  variant: WbButtonVariant.primary,
                  block: true,
                  onPressed: _nothing,
                ),
                const SizedBox(height: 8),
                const WbButton(
                  'I have a pass',
                  block: true,
                  onPressed: _nothing,
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

/// Keeps the shadow of a band, but cuts it off at the edge of the page.
class _PageEdge extends CustomClipper<Rect> {
  const _PageEdge();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-16, -8, size.width + 16, size.height + 8);

  @override
  bool shouldReclip(_PageEdge old) => false;
}

/// Lets a child stick out at the end of a line.
class _Wider extends StatelessWidget {
  const _Wider({required this.by, required this.child});

  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      alignment: Alignment.topLeft,
      fit: OverflowBoxFit.deferToChild,
      minWidth: box.maxWidth + by,
      maxWidth: box.maxWidth + by,
      child: child,
    ),
  );
}

/// Sign-up: the person writes on the pass itself.
class PassScreen extends StatefulWidget {
  const PassScreen({super.key});

  @override
  State<PassScreen> createState() => _PassScreenState();
}

class _PassScreenState extends State<PassScreen> {
  String _handle = '@noor';
  int _face = 0;

  @override
  Widget build(BuildContext context) => Phone(
    time: '19:03',
    children: [
      WbAppBar(leading: _back, title: 'Your pass'),
      _page(gap: 12, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), [
        Center(
          child: WbPass.editable(
            name: 'Noor Haddad',
            handle: _handle,
            home: 'Lisbon',
            serial: '004127',
            face: _face,
            onHandle: (v) => setState(() => _handle = v),
          ),
        ),
        _caption('Pick a face'),
        WbFacePicker(
          handle: _handle,
          value: _face,
          onChanged: (v) => setState(() => _face = v),
        ),
        _check('Anyone can see my bands', ticked: true),
        const WbButton(
          'Print my pass',
          variant: WbButtonVariant.primary,
          block: true,
          onPressed: _nothing,
        ),
      ]),
    ],
  );
}

/// Finding a show.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('explore'),
    children: [
      WbAppBar(title: 'Explore', trailing: _icon(WbIcons.map, 'Map')),
      const SizedBox(height: 16),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: WbField(
          style: WbFieldStyle.box,
          label: 'Act, show or venue',
          hideLabel: true,
          icon: WbIcons.search,
          placeholder: 'Act, show or venue',
        ),
      ),
      const SizedBox(height: 16),
      Live(
        WbCategory.comedy,
        (chosen, set) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
          child: Row(
            spacing: 8,
            children: [
              for (final c in WbCategory.defaults)
                WbChip.category(c, selected: c == chosen, onTap: () => set(c)),
            ],
          ),
        ),
      ),
      _page(const [
        WbStageFrame(
          title: 'Dev Okafor',
          tags: ['TONIGHT', 'COMEDY'],
          foot: 'TEATRO DO CAIS · 20:00',
          child: WbDitherPhoto(
            height: 150,
            scene: WbScene.mic,
            category: WbCategory.comedy,
            seed: 'ex',
            alt: 'A microphone against a brick wall',
          ),
        ),
        WbWindow(
          title: 'Who is going this week',
          flush: true,
          child: Column(
            children: [
              WbListRow(
                title: 'Priya Nandakumar',
                sub: 'Thu 17 · Teatro do Cais',
                value: '12',
                leading: WbSprite(WbSprites.mic),
                onTap: _nothing,
              ),
              WbListRow(
                title: 'Two Left Feet',
                sub: 'Fri 18 · Harbour Rooms',
                value: '4',
                leading: WbSprite(WbSprites.mic),
                onTap: _nothing,
              ),
              WbListRow(
                title: 'The Late Shift',
                sub: 'Sat 19 · Teatro do Cais',
                value: '31',
                leading: WbSprite(WbSprites.mic),
                divider: false,
                onTap: _nothing,
              ),
            ],
          ),
        ),
      ]),
    ],
  );
}

/// The first step of logging: a sheet with results near the thumb.
class PickScreen extends StatelessWidget {
  const PickScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    over: WbSheet(
      title: 'So I went to…',
      onClose: _nothing,
      footer: [
        _caption('Not here?'),
        const WbButton('Add the show', icon: WbIcons.plus, onPressed: _nothing),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: WbField(
              style: WbFieldStyle.box,
              label: 'Act, show or venue',
              hideLabel: true,
              icon: WbIcons.search,
              value: 'paper',
            ),
          ),
          const WbListRow(
            selected: true,
            title: 'Paper Lanterns',
            sub: 'Harbour Rooms',
            value: 'Last night',
            leading: WbSprite(WbSprites.disc),
            onTap: _nothing,
          ),
          for (final (title, sub, sprite) in const [
            ('Paper Lanterns', '9 Oct · Casa Velha, Porto', WbSprites.disc),
            ('Paper Tigers (matinee)', '28 Nov · Kala Hall', WbSprites.mask),
            ('Paperback Comedy Club', 'Every Tuesday · Leeds', WbSprites.mic),
          ])
            WbListRow(
              title: title,
              sub: sub,
              chevron: true,
              divider: sprite != WbSprites.mic,
              leading: WbSprite(sprite),
              onTap: _nothing,
            ),
        ],
      ),
    ),
    children: [
      WbAppBar(trailing: _icon(WbIcons.notification, 'Notifications')),
      _page([_teosNight]),
    ],
  );
}

/// One night on its own page, with the real photo and its replies.
class NightScreen extends StatelessWidget {
  const NightScreen({super.key});

  static Widget _reply(String who, String when, String text) => Builder(
    builder: (context) => WbBox(
      style: WbBoxStyle(
        lines: WbLines(
          bottom: WbLine(WbTheme.of(context).outline, dashed: true),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          WbAvatar(handle: who),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_caption('$who · $when'), _note(text)],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('home'),
    children: [
      WbAppBar(
        leading: _back,
        title: 'Noor went to',
        trailing: _icon(WbIcons.moreHorizontal, 'More'),
      ),
      _page([
        Stack(
          children: [
            const WbNightPhoto(
              height: 190,
              showsOriginal: true,
              scene: WbScene.hands,
              seed: 'a',
              alt: 'Hands up under confetti',
            ),
            Padding(
              padding: const EdgeInsets.only(top: 180),
              child: LayoutBuilder(
                builder: (context, box) => OverflowBox(
                  fit: OverflowBoxFit.deferToChild,
                  minWidth: box.maxWidth + 16,
                  maxWidth: box.maxWidth + 16,
                  child: WbBand(Samples.lanternsFull, large: true),
                ),
              ),
            ),
          ],
        ),
        _note(
          'They opened with the quiet one, which nobody does. By the third '
          'song the whole balcony was singing the bass line.',
        ),
        Row(
          children: [
            Expanded(child: _caption('With Teo and Imogen')),
            Live(
              true,
              (on, set) => WbIconButton(
                WbIcons.heart,
                label: 'Liked',
                on: on,
                onPressed: () => set(!on),
              ),
            ),
            const SizedBox(width: 4),
            _icon(WbIcons.bookmark, 'Add to list'),
          ],
        ),
        WbWindow(
          title: 'Replies',
          flush: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _reply('@teo', '2h', 'You missed the last train for this.'),
              _reply('@imogen', '1h', 'Worth it.'),
            ],
          ),
        ),
      ]),
    ],
  );
}

/// A list someone made. The serial on each band is its place in the order.
class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) => Phone(
    tight: true,
    bar: _tabs('explore', quiet: true),
    children: [
      WbAppBar(
        leading: _back,
        title: 'List',
        trailing: _icon(WbIcons.upload, 'Share'),
      ),
      _page([
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const WbText(
              'Openers better than the headliner',
              type: WbType.pixel32,
            ),
            _caption('By @imogen · 5 shows · 212 saves'),
          ],
        ),
        _note('Get there at doors. I mean it.'),
        const WbWindow(
          title: 'In order',
          flush: true,
          child: WbBandStack(bands: Samples.list),
        ),
        Row(
          spacing: 8,
          children: [
            const Expanded(
              child: WbButton(
                'Save this list',
                variant: WbButtonVariant.primary,
                icon: WbIcons.bookmark,
                block: true,
                onPressed: _nothing,
              ),
            ),
            _icon(WbIcons.heart, 'Like'),
          ],
        ),
      ]),
    ],
  );
}
