enum CelestialEventType {
  eclipse,
  moonPhase,
  meteorShower,
  conjunction,
  season,
  other,
}

class CelestialEvent {
  final String title;
  final DateTime date;
  final String description;
  final CelestialEventType type;
  final bool isMajor; // For highlighting in UI
  final String educationalInfo;
  final String? imagePath;

  CelestialEvent({
    required this.title,
    required this.date,
    required this.description,
    required this.type,
    this.isMajor = false,
    this.educationalInfo = '',
    this.imagePath,
  });
  DateTime getBestNotificationTime() {
    // Default to 8 PM for night events
    int hour = 20;

    switch (type) {
      case CelestialEventType.eclipse:
        if (title.toLowerCase().contains('solar')) {
          hour = 9; // Morning for solar events
        }
        break;
      case CelestialEventType.season:
        hour = 9; // Morning for seasonal events
        break;
      case CelestialEventType.meteorShower:
        hour = 21; // 9 PM for meteor showers
        break;
      default:
        hour = 20; // 8 PM for moon phases etc
    }

    return DateTime(date.year, date.month, date.day, hour);
  }
}
