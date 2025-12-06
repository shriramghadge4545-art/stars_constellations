import '../models/celestial_event.dart';

final List<CelestialEvent> celestialEvents = [
  CelestialEvent(
    date: DateTime(2025, 3, 20),
    title: "Vernal Equinox",
    description: "The beginning of spring in the Northern Hemisphere.",
    type: CelestialEventType.season,
    isMajor: true,
    imagePath: 'assets/images/sun_season.png',
  ),
  CelestialEvent(
    date: DateTime(2025, 6, 21),
    title: "Summer Solstice",
    description: "The longest day of the year in the Northern Hemisphere.",
    type: CelestialEventType.season,
    isMajor: true,
    imagePath: 'assets/images/sun_season.png',
  ),
  CelestialEvent(
    date: DateTime(2025, 9, 22),
    title: "Autumnal Equinox",
    description: "The beginning of fall in the Northern Hemisphere.",
    type: CelestialEventType.season,
    isMajor: true,
    imagePath: 'assets/images/sun_season.png',
  ),
  CelestialEvent(
    date: DateTime(2025, 12, 21),
    title: "Winter Solstice",
    description: "The shortest day of the year in the Northern Hemisphere.",
    type: CelestialEventType.season,
    isMajor: true,
    imagePath: 'assets/images/sun_season.png',
  ),
];
