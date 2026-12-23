import 'package:flutter/widgets.dart';
import 'package:wristband/wristband.dart';

import 'demo.dart';
import 'samples.dart';
import 'screens.dart';

void _nothing() {}

/// One entry of the gallery. The name is also the name of its picture.
class GalleryItem {
  const GalleryItem(this.name, this.group, this.build);

  final String name;
  final String group;
  final WidgetBuilder build;
}

/// A chip that can be switched on and off.
Widget _chip(WbCategory category, {bool selected = false}) => Live(
  selected,
  (on, set) => WbChip.category(category, selected: on, onTap: () => set(!on)),
);

Widget _icon(WbIcons icon, String label) =>
    WbIconButton(icon, label: label, onPressed: _nothing);

Widget _caption(String text) => Builder(
  builder: (context) =>
      WbText(text, type: WbType.label14, color: WbTheme.of(context).inkMuted),
);

Widget _note(String text) =>
    WbText(text, type: WbType.note, wrap: WbWrap.pretty);

/// Every component with the sample data of the approved design, then the
/// twelve screens.
final List<GalleryItem> galleryItems = [
  GalleryItem(
    'Band',
    'The band',
    (_) => demoGrid([
      WbBand(Samples.lanternsFull, large: true),
      WbBand(Samples.dev.copyWith(date: 'THU 3 DEC 2026'), large: true),
      const WbBand(Samples.salt),
      const WbBand(Samples.understudies),
      const WbBand(Samples.marigold),
      const WbBand(Samples.kite),
    ]),
  ),
  GalleryItem(
    'BandStack',
    'The band',
    (_) => demoColumn(const [
      WbWindow(
        title: 'Bands',
        flush: true,
        child: WbBandStack(
          bands: [
            Samples.lanterns,
            Samples.dev,
            Samples.understudies,
            Samples.kite,
          ],
        ),
      ),
    ]),
  ),
  GalleryItem(
    'YearGrid',
    'The band',
    (_) => demoColumn([
      WbWindow(
        title: '2026.DSK',
        footer: [_caption('27 nights out, 338 in')],
        child: const WbYearGrid(year: 2026, nights: Samples.year),
      ),
    ]),
  ),
  GalleryItem(
    'Pass',
    'The band',
    (_) => demoRow(const [
      WbPass(
        name: 'Noor Haddad',
        handle: '@noor',
        home: 'Lisbon',
        serial: '004127',
      ),
      WbPass(
        small: true,
        name: 'Noor Haddad',
        handle: '@noor',
        home: 'Lisbon',
        serial: '004127',
      ),
    ]),
  ),
  GalleryItem(
    'FacePicker',
    'The band',
    (_) => demoColumn([
      Live(
        0,
        (face, set) =>
            WbFacePicker(handle: '@noor', value: face, onChanged: set),
      ),
    ]),
  ),
  GalleryItem(
    'Stats',
    'The band',
    (_) => demoRow(const [
      WbStats([('27', 'this year'), ('112', 'all time'), ('41', 'venues')]),
    ]),
  ),
  GalleryItem(
    'Slip',
    'The band',
    (_) => demoColumn([
      WbSlip(
        band: Samples.lanternsFull.withoutRating(),
        children: [
          Live(
            4.5,
            (stars, set) =>
                WbStarRating(value: stars, size: 36, onChanged: set),
          ),
          const WbField(
            style: WbFieldStyle.area,
            label: 'What happened',
            value: 'Cried at the second song. Would cry again.',
          ),
          const WbField(label: 'With', value: 'Teo, Imogen'),
        ],
      ),
    ]),
  ),
  GalleryItem(
    'NightCard',
    'The band',
    (_) => demoColumn([
      Live(
        true,
        (liked, set) => WbNightCard(
          name: 'Noor',
          handle: '@noor',
          when: 'last night',
          liked: liked,
          onLike: () => set(!liked),
          onReply: _nothing,
          band: Samples.lanterns,
          note: 'Cried at the second song. Would cry again.',
          scene: WbScene.stage,
        ),
      ),
    ]),
  ),
  GalleryItem(
    'ShareCard',
    'The band',
    (_) => demoRow([
      WbShareCard(
        band: Samples.lanternsFull,
        note: 'Cried at the second song. Would cry again.',
        handle: '@noor',
      ),
      const WbShareCard(
        band: Samples.salt,
        scene: WbScene.field,
        note: 'Three days, one pair of socks.',
        handle: '@noor',
      ),
    ]),
  ),
  GalleryItem(
    'DitherPhoto',
    'Pictures',
    (_) => demoGrid([
      for (final (scene, alt) in const [
        (WbScene.stage, 'Band on stage under light beams'),
        (WbScene.booth, 'Someone behind the decks'),
        (WbScene.amps, 'A guitar against a wall of amplifiers'),
        (WbScene.hands, 'Hands up under confetti'),
        (WbScene.mic, 'Microphone in a spotlight'),
        (WbScene.stool, 'A stool with a glass of water'),
        (WbScene.tables, 'A small room with lamps on the tables'),
        (WbScene.field, 'Tents at sunset'),
        (WbScene.wheel, 'A big wheel at dusk'),
        (WbScene.mainstage, 'The main stage from the crowd'),
        (WbScene.curtain, 'Two actors in a spotlight'),
        (WbScene.masks, 'Two masks on a curtain'),
        (WbScene.seats, 'The stage from the back row'),
      ])
        WbDitherPhoto(
          height: 130,
          category: WbCategory.defaults.firstWhere(
            (c) => c.scenes.contains(scene),
          ),
          scene: scene,
          seed: scene.name,
          alt: alt,
        ),
    ]),
  ),
  GalleryItem(
    'NightPhoto',
    'Pictures',
    (_) => demoColumn(const [
      WbNightPhoto(
        showsOriginal: true,
        scene: WbScene.hands,
        seed: 'np',
        alt: 'Hands up under confetti',
      ),
    ]),
  ),
  GalleryItem(
    'StageFrame',
    'Pictures',
    (_) => demoColumn(const [
      WbStageFrame(
        title: 'Paper Lanterns',
        big: true,
        tags: ['LIVE', 'MUSIC'],
        foot: 'DOORS 19:00 · HARBOUR ROOMS',
        child: WbDitherPhoto(
          height: 230,
          scene: WbScene.stage,
          alt: 'Band on stage under light beams',
        ),
      ),
    ]),
  ),
  GalleryItem(
    'Window',
    'Windows',
    (_) => demoGrid([
      WbWindow(
        title: 'Who was there',
        child: between(
          const WbAvatarRow(
            handles: ['@noor', '@teo', '@imogen', '@kaz'],
            total: 31,
          ),
          const WbButton('See all', onPressed: _nothing),
        ),
      ),
      WbWindow(
        title: 'Log a night',
        tone: WbTone.active,
        onClose: _nothing,
        child: _note('So I went to…'),
      ),
      WbWindow(
        title: 'Tonight in Lisbon',
        tone: WbTone.plain,
        footer: [
          _caption('3 shows'),
          const WbButton('Open', onPressed: _nothing),
        ],
        child: _caption('Doors 19:00'),
      ),
      WbWindow(
        title: 'Imogen, on Paper Lanterns',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 20,
          children: [
            _note(
              'They opened with the quiet one, which nobody does. By the '
              'third song the whole balcony was singing the bass line.',
            ),
            _note(
              'The lights failed halfway through and they carried on in the '
              'dark for six minutes. I have been to louder shows and longer '
              'ones. I have not been to a better one.',
            ),
          ],
        ),
      ),
    ]),
  ),
  GalleryItem(
    'AppBar',
    'Windows',
    (_) => demoColumn(padding: 0, [
      WbAppBar(
        leading: _icon(WbIcons.arrowLeft, 'Back'),
        title: 'Harbour Rooms',
        trailing: _icon(WbIcons.moreHorizontal, 'More'),
      ),
    ]),
  ),
  GalleryItem(
    'Dialog',
    'Windows',
    (_) => demoColumn([
      WbDialog(
        title: 'Not saved yet',
        sprite: WbSprites.floppy,
        onClose: _nothing,
        actions: const [
          WbButton('Throw away', onPressed: _nothing),
          WbButton(
            'Keep draft',
            variant: WbButtonVariant.primary,
            onPressed: _nothing,
          ),
        ],
        child: _note(
          'You are offline. Your band is on this phone and will post when '
          'you are back.',
        ),
      ),
    ]),
  ),
  GalleryItem(
    'Sheet',
    'Windows',
    (_) => Align(
      alignment: Alignment.topLeft,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 392),
        child: SizedBox(
          height: 396,
          child: WbSheet(
            title: 'So I went to…',
            onClose: _nothing,
            footer: [
              _caption('Not here?'),
              const WbButton(
                'Add the show',
                icon: WbIcons.plus,
                onPressed: _nothing,
              ),
            ],
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: WbField(
                    style: WbFieldStyle.box,
                    label: 'Act, show or venue',
                    hideLabel: true,
                    icon: WbIcons.search,
                    value: 'paper',
                  ),
                ),
                WbListRow(
                  selected: true,
                  title: 'Paper Lanterns',
                  sub: 'Harbour Rooms, Lisbon',
                  value: 'Last night',
                  leading: WbSprite(WbSprites.disc),
                  onTap: _nothing,
                ),
                WbListRow(
                  title: 'Paper Tigers (matinee)',
                  sub: '28 Nov · Kala Hall',
                  chevron: true,
                  divider: false,
                  leading: WbSprite(WbSprites.mask),
                  onTap: _nothing,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
  GalleryItem(
    'TabBar',
    'Windows',
    (_) => demoColumn(padding: 0, [
      Live(
        'home',
        (tab, set) => WbTabBar(
          active: tab,
          onChanged: set,
          onLog: _nothing,
          clock: const ('SAT 12', '23:48'),
        ),
      ),
    ]),
  ),
  GalleryItem(
    'ListRow',
    'Windows',
    (_) => demoColumn(const [
      WbWindow(
        title: 'Search: "paper"',
        flush: true,
        child: Column(
          children: [
            WbListRow(
              title: 'Paper Lanterns',
              sub: 'Act · 41 shows logged',
              leading: WbSprite(WbSprites.disc),
              selected: true,
              value: '4.3',
              onTap: _nothing,
            ),
            WbListRow(
              title: 'Paperback Comedy Club',
              sub: 'Venue · Leeds',
              leading: WbSprite(WbSprites.mic),
              chevron: true,
              onTap: _nothing,
            ),
            WbListRow(
              title: 'Paper Tigers (matinee)',
              sub: 'Show · Kala Hall, Mumbai',
              leading: WbSprite(WbSprites.mask),
              chevron: true,
              divider: false,
              onTap: _nothing,
            ),
          ],
        ),
      ),
    ]),
  ),
  GalleryItem(
    'ScrollPane',
    'Windows',
    (_) => demoColumn([
      WbWindow(
        title: 'Setlist',
        flush: true,
        child: WbScrollPane(
          height: 160,
          label: 'Setlist',
          child: Column(
            children: [
              for (final (i, t) in const [
                'Opening hours',
                'Second song',
                'Cardboard moon',
                'Low tide',
                'The long one',
                'Leave the light',
                'Encore',
              ].indexed)
                WbListRow(title: '${i + 1}. $t', divider: i < 6),
            ],
          ),
        ),
      ),
    ]),
  ),
  GalleryItem(
    'Button',
    'Controls',
    (_) => demoRow(const [
      WbButton(
        'Log last night',
        variant: WbButtonVariant.primary,
        icon: WbIcons.plus,
        onPressed: _nothing,
      ),
      WbButton('Share', icon: WbIcons.upload, onPressed: _nothing),
      WbButton('Pressed', pressed: true, onPressed: _nothing),
      WbButton(
        'Delete band',
        variant: WbButtonVariant.danger,
        icon: WbIcons.trash,
        onPressed: _nothing,
      ),
      WbButton('Pick a show first', onPressed: null),
    ]),
  ),
  GalleryItem(
    'IconButton',
    'Controls',
    (_) => demoRow([
      _icon(WbIcons.heart, 'Like'),
      Live(
        true,
        (on, set) => WbIconButton(
          WbIcons.heart,
          label: 'Liked',
          on: on,
          onPressed: () => set(!on),
        ),
      ),
      _icon(WbIcons.bookmark, 'Add to list'),
      _icon(WbIcons.upload, 'Share'),
      const WbIconButton(
        WbIcons.plus,
        label: 'Log',
        variant: WbButtonVariant.primary,
        onPressed: _nothing,
      ),
    ]),
  ),
  GalleryItem(
    'Segmented',
    'Controls',
    (_) => demoRow([
      Live(
        'Year',
        (range, set) => WbSegmented(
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
      Live(
        0,
        (view, set) => WbSegmented(
          label: 'View',
          value: view,
          onChanged: set,
          options: const [
            WbOption(0, 'Stack', icon: WbIcons.bulletlist),
            WbOption(1, 'Map', icon: WbIcons.map),
            WbOption(2, 'Year', icon: WbIcons.calendar),
          ],
        ),
      ),
    ]),
  ),
  GalleryItem(
    'Toggle',
    'Controls',
    (_) => demoRow([
      Live(
        true,
        (on, set) => WbToggle(
          label: 'Show me as going to friends',
          value: on,
          onChanged: set,
        ),
      ),
      Live(
        false,
        (on, set) => WbToggle(label: 'Weekly email', value: on, onChanged: set),
      ),
    ]),
  ),
  GalleryItem(
    'Checkbox',
    'Controls',
    (_) => demoColumn([
      Live(
        true,
        (on, set) =>
            WbCheckbox(label: 'I went with someone', value: on, onChanged: set),
      ),
      Live(
        false,
        (on, set) => WbCheckbox(
          label: 'This was a free show',
          value: on,
          onChanged: set,
        ),
      ),
    ]),
  ),
  GalleryItem(
    'Chip',
    'Controls',
    (_) => demoRow([
      _chip(WbCategory.music, selected: true),
      _chip(WbCategory.comedy),
      _chip(WbCategory.festival),
      _chip(WbCategory.theatre),
      Live(
        false,
        (on, set) =>
            WbChip('This weekend', selected: on, onTap: () => set(!on)),
      ),
    ]),
  ),
  GalleryItem(
    'Field',
    'Controls',
    (_) => demoGrid(const [
      Column(
        spacing: 12,
        children: [
          WbField(label: 'Where', value: 'Vale Street Social'),
          WbField(label: 'Seat', placeholder: 'Optional'),
          WbField(
            label: 'Date',
            value: '32 December',
            error: 'That day does not exist.',
          ),
        ],
      ),
      WbField(
        style: WbFieldStyle.box,
        icon: WbIcons.search,
        label: 'So I went to…',
        placeholder: 'Act, show or venue',
        hint: 'Typos are fine.',
      ),
    ]),
  ),
  GalleryItem(
    'StarRating',
    'Data',
    (_) => demoRow([
      Live(
        3.5,
        (stars, set) => WbStarRating(value: stars, size: 36, onChanged: set),
      ),
      const WbStarRating(value: 4.5),
      const WbStarRating(value: 0),
    ]),
  ),
  GalleryItem(
    'RatingBars',
    'Data',
    (_) => demoColumn(const [
      WbRatingBars(average: '4.3', counts: Samples.ratings),
    ]),
  ),
  GalleryItem(
    'BlockProgress',
    'Data',
    (_) => demoColumn(const [
      WbBlockProgress(value: 0.6, label: 'Printing your band'),
    ]),
  ),
  GalleryItem(
    'Avatar',
    'Data',
    (_) => demoRow(const [
      WbAvatar(handle: '@noor', size: 48),
      WbAvatar(handle: '@teo', size: 48),
      WbAvatar(handle: '@imogen', size: 48),
      WbAvatar(handle: '@kaz', size: 48),
      WbAvatar(handle: '@bela'),
    ]),
  ),
  GalleryItem(
    'AvatarRow',
    'Data',
    (_) => demoRow(const [
      WbAvatarRow(handles: ['@noor', '@teo', '@imogen', '@kaz'], total: 31),
    ]),
  ),
  GalleryItem(
    'Grille',
    'Data',
    (_) => demoRow(const [WbGrille(label: 'SIDE B'), WbGrille()]),
  ),
  GalleryItem(
    'Icon',
    'Pixel art',
    (_) => demoRow([for (final i in WbIcons.values) WbIcon(i, label: i.name)]),
  ),
  GalleryItem(
    'Sprite',
    'Pixel art',
    (_) => demoRow([
      for (final s in WbSprites.values) WbSprite(s, size: 48, label: s.name),
    ]),
  ),
  GalleryItem('screen-welcome', 'Screens', (_) => const WelcomeScreen()),
  GalleryItem('screen-make-your-pass', 'Screens', (_) => const PassScreen()),
  GalleryItem('screen-home', 'Screens', (_) => const HomeScreen()),
  GalleryItem('screen-explore', 'Screens', (_) => const ExploreScreen()),
  GalleryItem('screen-show', 'Screens', (_) => const ShowScreen()),
  GalleryItem('screen-pick-a-show', 'Screens', (_) => const PickScreen()),
  GalleryItem('screen-log-a-night', 'Screens', (_) => const LogScreen()),
  GalleryItem('screen-printed-band', 'Screens', (_) => const PrintedScreen()),
  GalleryItem('screen-one-night', 'Screens', (_) => const NightScreen()),
  GalleryItem('screen-you', 'Screens', (_) => const YouScreen()),
  GalleryItem('screen-year', 'Screens', (_) => const YearScreen()),
  GalleryItem('screen-list', 'Screens', (_) => const ListScreen()),
];
