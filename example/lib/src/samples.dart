import 'package:wristband/wristband.dart';

/// The made-up people and nights in every picture.
abstract final class Samples {
  static const lanterns = WbBandData(
    act: 'Paper Lanterns',
    venue: 'Harbour Rooms, Lisbon',
    date: '12 DEC',
    category: WbCategory.music,
    rating: 4.5,
    serial: '0027',
  );
  static final lanternsFull = lanterns.copyWith(date: 'SAT 12 DEC 2026');
  static const dev = WbBandData(
    act: 'Dev Okafor: Soft Launch',
    venue: 'Vale Street Social, Leeds',
    date: '3 DEC',
    category: WbCategory.comedy,
    rating: 4,
    serial: '0026',
  );
  static const salt = WbBandData(
    act: 'Saltwater Weekender',
    venue: 'Pier Field, Cork',
    date: 'AUG 14–16',
    category: WbCategory.festival,
    rating: 5,
    serial: '0019',
  );
  static const understudies = WbBandData(
    act: 'The Understudies',
    venue: 'Kala Hall, Mumbai',
    date: '20 NOV',
    category: WbCategory.theatre,
    rating: 3.5,
    serial: '0025',
  );
  static const marigold = WbBandData(
    act: 'Marigold Static',
    venue: 'Harbour Rooms, Lisbon',
    date: '29 JAN',
    category: WbCategory.music,
    going: true,
    serial: '0028',
  );
  static const kite = WbBandData(
    act: 'Kite Season',
    venue: 'The Old Baths, Utrecht',
    date: '8 NOV',
    category: WbCategory.music,
    rating: 4,
    serial: '0024',
  );

  /// Someone's list, where the serial is the place in the order.
  static const list = [
    WbBandData(
      act: 'Low Tide Choir',
      venue: 'St Brannoc Hall, Cork',
      date: '2 MAY',
      category: WbCategory.music,
      rating: 5,
      serial: '01',
    ),
    WbBandData(
      act: 'Night Ferry',
      venue: 'Harbour Rooms, Lisbon',
      date: '9 JAN',
      category: WbCategory.music,
      rating: 4.5,
      serial: '02',
    ),
    WbBandData(
      act: 'Glass Orchard',
      venue: 'The Old Baths, Utrecht',
      date: '17 OCT',
      category: WbCategory.music,
      rating: 4,
      serial: '03',
    ),
    WbBandData(
      act: 'Priya Nandakumar',
      venue: 'Kala Hall, Mumbai',
      date: '21 MAR',
      category: WbCategory.comedy,
      rating: 4.5,
      serial: '04',
    ),
    WbBandData(
      act: 'Tin Parade',
      venue: 'Pier Field, Cork',
      date: '15 AUG',
      category: WbCategory.festival,
      rating: 4,
      serial: '05',
    ),
  ];

  /// The nights of 2026.
  static const year = [
    WbYearNight(1, 9, WbCategory.music, act: 'Night'),
    WbYearNight(1, 24, WbCategory.comedy, act: 'Night'),
    WbYearNight(2, 6, WbCategory.music, act: 'Night'),
    WbYearNight(2, 14, WbCategory.theatre, act: 'Night'),
    WbYearNight(3, 1, WbCategory.music, act: 'Night'),
    WbYearNight(3, 20, WbCategory.music, act: 'Night'),
    WbYearNight(3, 21, WbCategory.comedy, act: 'Night'),
    WbYearNight(4, 11, WbCategory.music, act: 'Night'),
    WbYearNight(4, 30, WbCategory.theatre, act: 'Night'),
    WbYearNight(5, 8, WbCategory.music, act: 'Night'),
    WbYearNight(5, 23, WbCategory.music, act: 'Night'),
    WbYearNight(6, 5, WbCategory.comedy, act: 'Night'),
    WbYearNight(6, 19, WbCategory.music, act: 'Night'),
    WbYearNight(7, 3, WbCategory.festival, act: 'Night'),
    WbYearNight(7, 4, WbCategory.festival, act: 'Night'),
    WbYearNight(7, 25, WbCategory.music, act: 'Night'),
    WbYearNight(8, 14, WbCategory.festival, act: 'Night'),
    WbYearNight(8, 15, WbCategory.festival, act: 'Night'),
    WbYearNight(8, 16, WbCategory.festival, act: 'Night'),
    WbYearNight(9, 12, WbCategory.music, act: 'Night'),
    WbYearNight(9, 26, WbCategory.comedy, act: 'Night'),
    WbYearNight(10, 10, WbCategory.music, act: 'Night'),
    WbYearNight(10, 17, WbCategory.music, act: 'Night'),
    WbYearNight(11, 8, WbCategory.music, act: 'Night'),
    WbYearNight(11, 20, WbCategory.theatre, act: 'Night'),
    WbYearNight(12, 3, WbCategory.comedy, act: 'Night'),
    WbYearNight(12, 12, WbCategory.music, act: 'Night'),
    WbYearNight(12, 29, WbCategory.music, act: 'Marigold Static', going: true),
  ];

  /// How often each rating was given, from half a star to five.
  static const ratings = [1, 0, 2, 1, 3, 6, 14, 31, 44, 29];
}
