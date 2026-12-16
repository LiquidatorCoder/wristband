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
}
