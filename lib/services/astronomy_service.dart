import '../models/celestial_event.dart';

class AstronomyService {
  // Singleton pattern
  static final AstronomyService _instance = AstronomyService._internal();
  factory AstronomyService() => _instance;
  AstronomyService._internal();

  /// Returns a list of celestial events for the given month.
  Future<List<CelestialEvent>> getEventsForMonth(DateTime month) async {
    List<CelestialEvent> events = [];

    // Calculate events for each day of the month
    int daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      DateTime date = DateTime(month.year, month.month, day);

      // 1. Moon Phases
      _addMoonPhaseEvent(date, events);

      // 2. Seasons (Approximate)
      _addSeasonEvent(date, events);

      // 3. Meteor Showers (Fixed dates)
      _addMeteorShowerEvent(date, events);

      // 4. Eclipses (Hardcoded)
      _addEclipseEvent(date, events);
    }

    return events;
  }

  void _addMoonPhaseEvent(DateTime date, List<CelestialEvent> events) {
    // Approximate Moon Phase Calculation
    // Reference: New Moon on Jan 6, 2000
    // Synodic Month: 29.530588 days

    DateTime refDate = DateTime.utc(2000, 1, 6, 18, 14);
    double daysSinceRef = date.difference(refDate).inMinutes / 1440.0;
    double synodicMonth = 29.530588;

    double phase = (daysSinceRef % synodicMonth) / synodicMonth;

    double currentPhase = phase;
    // Normalize to 0-1
    if (currentPhase < 0) currentPhase += 1;

    String? phaseName;
    CelestialEventType type = CelestialEventType.moonPhase;

    // 0.00 - 0.02 -> New Moon
    // 0.24 - 0.26 -> First Quarter
    // 0.49 - 0.51 -> Full Moon
    // 0.74 - 0.76 -> Last Quarter

    if (currentPhase < 0.02 || currentPhase > 0.98) {
      phaseName = "New Moon";
    } else if (currentPhase > 0.23 && currentPhase < 0.27) {
      phaseName = "First Quarter";
    } else if (currentPhase > 0.48 && currentPhase < 0.52) {
      phaseName = "Full Moon";
    } else if (currentPhase > 0.73 && currentPhase < 0.77) {
      phaseName = "Last Quarter";
    }

    if (phaseName != null) {
      events.add(CelestialEvent(
        title: phaseName,
        date: date,
        description: "The moon is in its $phaseName phase.",
        type: type,
        isMajor: phaseName == "Full Moon" || phaseName == "New Moon",
        educationalInfo: _getMoonPhaseInfo(phaseName),
      ));
    }
  }

  String _getMoonPhaseInfo(String phase) {
    switch (phase) {
      case "New Moon":
        return "The Moon is between Earth and the Sun, making it invisible from Earth.";
      case "First Quarter":
        return "The Moon is 90 degrees away from the Sun, half-illuminated.";
      case "Full Moon":
        return "The Moon is opposite the Sun, fully illuminated.";
      case "Last Quarter":
        return "The Moon is 270 degrees away from the Sun, half-illuminated.";
      default:
        return "";
    }
  }

  void _addSeasonEvent(DateTime date, List<CelestialEvent> events) {
    // Approximate Solstices and Equinoxes
    if (date.month == 3 && (date.day == 20 || date.day == 21)) {
      if (date.day == 20) {
        events.add(CelestialEvent(
            title: "Vernal Equinox",
            date: date,
            description: "Start of Spring (Northern Hemisphere)",
            type: CelestialEventType.season,
            isMajor: true,
            educationalInfo:
                "Day and night are approximately equal length. Marks the beginning of spring in the Northern Hemisphere."));
      }
    } else if (date.month == 6 && (date.day == 20 || date.day == 21)) {
      if (date.day == 21) {
        events.add(CelestialEvent(
            title: "Summer Solstice",
            date: date,
            description: "Longest day of the year (Northern Hemisphere)",
            type: CelestialEventType.season,
            isMajor: true,
            educationalInfo:
                "The North Pole is tilted closest to the Sun. Marks the beginning of summer in the Northern Hemisphere."));
      }
    } else if (date.month == 9 && (date.day == 22 || date.day == 23)) {
      if (date.day == 22) {
        events.add(CelestialEvent(
            title: "Autumnal Equinox",
            date: date,
            description: "Start of Autumn (Northern Hemisphere)",
            type: CelestialEventType.season,
            isMajor: true,
            educationalInfo:
                "Day and night are approximately equal length. Marks the beginning of autumn in the Northern Hemisphere."));
      }
    } else if (date.month == 12 && (date.day == 21 || date.day == 22)) {
      if (date.day == 21) {
        events.add(CelestialEvent(
            title: "Winter Solstice",
            date: date,
            description: "Shortest day of the year (Northern Hemisphere)",
            type: CelestialEventType.season,
            isMajor: true,
            educationalInfo:
                "The North Pole is tilted furthest from the Sun. Marks the beginning of winter in the Northern Hemisphere."));
      }
    }
  }

  void _addMeteorShowerEvent(DateTime date, List<CelestialEvent> events) {
    if (date.month == 1 && date.day == 4) {
      _addShower(date, "Quadrantids", "Asteroid 2003 EH1", events);
    }
    if (date.month == 4 && date.day == 22) {
      _addShower(date, "Lyrids", "Comet C/1861 G1 Thatcher", events);
    }
    if (date.month == 5 && date.day == 6) {
      _addShower(date, "Eta Aquariids", "Halley's Comet", events);
    }
    if (date.month == 8 && date.day == 12) {
      _addShower(date, "Perseids", "Comet Swift-Tuttle", events);
    }
    if (date.month == 10 && date.day == 21) {
      _addShower(date, "Orionids", "Halley's Comet", events);
    }
    if (date.month == 11 && date.day == 17) {
      _addShower(date, "Leonids", "Comet Tempel-Tuttle", events);
    }
    if (date.month == 12 && date.day == 14) {
      _addShower(date, "Geminids", "Asteroid 3200 Phaethon", events);
    }
  }

  void _addEclipseEvent(DateTime date, List<CelestialEvent> events) {
    // Hardcoded Eclipses for 2024-2025
    if (date.year == 2024) {
      if (date.month == 3 && date.day == 25) {
        events.add(CelestialEvent(
          title: "Penumbral Lunar Eclipse",
          date: date,
          description: "The Moon passes through Earth's penumbra.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "Subtle darkening of the Moon. Visible from Americas, Europe, Africa.",
        ));
      } else if (date.month == 4 && date.day == 8) {
        events.add(CelestialEvent(
          title: "Total Solar Eclipse",
          date: date,
          description: "The Moon completely blocks the Sun.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "A spectacular event visible across North America. Requires eye protection!",
        ));
      } else if (date.month == 9 && date.day == 18) {
        events.add(CelestialEvent(
          title: "Partial Lunar Eclipse",
          date: date,
          description: "A small part of the Moon enters Earth's umbra.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo: "Visible from Americas, Europe, Africa.",
        ));
      } else if (date.month == 10 && date.day == 2) {
        events.add(CelestialEvent(
          title: "Annular Solar Eclipse",
          date: date,
          description:
              "The Moon covers the Sun's center, leaving a 'ring of fire'.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "Visible from South America. Requires eye protection!",
        ));
      }
    } else if (date.year == 2025) {
      if (date.month == 3 && date.day == 14) {
        events.add(CelestialEvent(
          title: "Total Lunar Eclipse",
          date: date,
          description:
              "The Moon turns blood red as it passes through Earth's shadow.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "Visible from Americas, Europe, Africa. Safe to view with naked eye.",
        ));
      } else if (date.month == 3 && date.day == 29) {
        events.add(CelestialEvent(
          title: "Partial Solar Eclipse",
          date: date,
          description: "The Moon covers a portion of the Sun.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "Visible from Europe, Asia, Africa. Requires eye protection!",
        ));
      } else if (date.month == 9 && date.day == 7) {
        events.add(CelestialEvent(
          title: "Total Lunar Eclipse",
          date: date,
          description:
              "The Moon turns blood red as it passes through Earth's shadow.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo: "Visible from Europe, Africa, Asia, Australia.",
        ));
      } else if (date.month == 9 && date.day == 21) {
        events.add(CelestialEvent(
          title: "Partial Solar Eclipse",
          date: date,
          description: "The Moon covers a portion of the Sun.",
          type: CelestialEventType.eclipse,
          isMajor: true,
          educationalInfo:
              "Visible from Australia, Antarctica. Requires eye protection!",
        ));
      }
    }
  }

  void _addShower(DateTime date, String name, String parentBody,
      List<CelestialEvent> events) {
    events.add(CelestialEvent(
      title: "$name Meteor Shower",
      date: date,
      description: "Peak activity of the $name meteor shower.",
      type: CelestialEventType.meteorShower,
      isMajor: true,
      educationalInfo:
          "Caused by Earth passing through debris left by $parentBody. Best viewed after midnight.",
    ));
  }
}
