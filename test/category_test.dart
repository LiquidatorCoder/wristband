import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wristband/wristband.dart';

import 'helpers.dart';

const _film = WbCategory('Film', color: Color(0xFF9FC5FF));

void main() {
  setUpAll(loadFonts);

  test('a translated kind keeps its colour and scenes', () {
    final musica = WbCategory.music.named('Música');
    expect(musica.word, 'Música');
    expect(musica.color, WbCategory.music.color);
    expect(musica, WbCategory.music.named('Música'));
    expect(musica, isNot(WbCategory.music));
    expect(musica.sceneFor('Kite'), WbCategory.music.sceneFor('Kite'));
  });

  test('every scene belongs to one kind of the design', () {
    expect([for (final c in WbCategory.defaults) ...c.scenes], WbScene.values);
  });

  test('an own kind always has a scene', () {
    expect(_film.sceneFor('Paris'), _film.sceneFor('Paris'));
    const bare = WbCategory('Bare', color: Color(0xFFFFFFFF), scenes: []);
    expect(WbScene.values, contains(bare.sceneFor('Paris')));
  });

  test('a year counts the kinds it is given', () {
    const film = WbYearNight(3, 4, _film, act: 'Paris');
    const music = WbYearNight(5, 6, WbCategory.music, act: 'Kite');
    expect(
      const WbYearGrid(year: 2026, nights: [music]).spoken,
      '1 nights in 2026: Music 1, Comedy 0, Festival 0, Theatre 0',
    );
    expect(
      const WbYearGrid(year: 2026, nights: [film, music]).spoken,
      '2 nights in 2026: Film 1, Music 1',
    );
    expect(
      const WbYearGrid(year: 2026, nights: [music], categories: [_film]).spoken,
      '1 nights in 2026: Film 0, Music 1',
    );
  });

  testWidgets('an own kind works on a band, a chip and a picture', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpPlain(
      tester,
      Column(
        children: [
          const WbBand(
            WbBandData(
              act: 'Paris',
              venue: 'Cinema Ideal',
              date: '4 MAR',
              category: _film,
              serial: '0001',
            ),
          ),
          WbChip.category(_film, onTap: () {}),
          const WbDitherPhoto(alt: 'Paris', category: _film, height: 80),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('Paris.*Film')), findsOneWidget);
    expect(find.bySemanticsLabel('Film'), findsOneWidget);
    handle.dispose();
  });
}
