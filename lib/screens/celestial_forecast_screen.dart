import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/astronomy_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/localization_service.dart';
import '../models/celestial_event.dart';
import '../app_state.dart';
import '../widgets/celestial_event_details_sheet.dart';

class CelestialForecastScreen extends StatefulWidget {
  const CelestialForecastScreen({super.key});

  @override
  State<CelestialForecastScreen> createState() =>
      _CelestialForecastScreenState();
}

class _CelestialForecastScreenState extends State<CelestialForecastScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<CelestialEvent>> _events = {};
  final AstronomyService _astronomyService = AstronomyService();
  bool _isLoading = false;

  // New State Variables
  String _searchQuery = "";
  bool _isLocationLoading = false;
  String? _userLocation;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEventsForMonth(_focusedDay);
    NotificationService().requestPermissions();
  }

  Future<void> _loadEventsForMonth(DateTime month) async {
    setState(() {
      _isLoading = true;
    });

    final eventsList = await _astronomyService.getEventsForMonth(month);

    setState(() {
      for (var event in eventsList) {
        final dateKey =
            DateTime(event.date.year, event.date.month, event.date.day);
        if (_events[dateKey] == null) {
          _events[dateKey] = [];
        }
        if (!_events[dateKey]!.any((e) => e.title == event.title)) {
          _events[dateKey]!.add(event);
        }
      }
      _isLoading = false;
    });
  }

  List<CelestialEvent> _getEventsForDay(DateTime day) {
    final dateKey = DateTime(day.year, day.month, day.day);
    return _events[dateKey] ?? [];
  }

  List<CelestialEvent> _getFilteredEvents() {
    final events = _getEventsForDay(_selectedDay ?? _focusedDay);
    if (_searchQuery.isEmpty) {
      return events;
    }
    return events
        .where((event) =>
            event.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> _fetchLocation() async {
    setState(() => _isLocationLoading = true);
    try {
      final position = await LocationService().getCurrentLocation();
      setState(() {
        _isLocationLoading = false;
        if (position != null) {
          _userLocation =
              "${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}";
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Location updated: $_userLocation")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Location permission denied or unavailable")),
          );
        }
      });
    } catch (e) {
      setState(() => _isLocationLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching location: $e")),
      );
    }
  }

  Future<void> _scheduleNotification(CelestialEvent event) async {
    try {
      await NotificationService().scheduleNotification(
        id: event.hashCode,
        title: "Upcoming: ${event.title}",
        body: event.description,
        scheduledDate: event.getBestNotificationTime(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Notification set for ${event.title}")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to set notification: $e")),
        );
      }
    }
  }

  Future<void> _scheduleAllMajorEvents() async {
    int count = 0;
    // Iterate through all events in the map
    for (var events in _events.values) {
      for (var event in events) {
        if (event.isMajor && event.date.isAfter(DateTime.now())) {
          await NotificationService().scheduleNotification(
            id: event.hashCode,
            title: "Upcoming: ${event.title}",
            body: event.description,
            scheduledDate: event.getBestNotificationTime(),
          );
          count++;
        }
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Scheduled reminders for $count major events"),
          backgroundColor: const Color(0xFF00E5FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF0B1026);
    const Color accentColor = Color(0xFF00E5FF);
    const Color secondaryAccent = Color(0xFFFF4081);
    const Color textColor = Colors.white;

    final locale = Localizations.localeOf(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: primaryColor,
      appBar: AppBar(
        title: Text(AppStrings.get('appTitle'),
            style: GoogleFonts.outfit(color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: accentColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            color: accentColor,
            tooltip: "Notify for all major events",
            onPressed: _scheduleAllMajorEvents,
          ),
          IconButton(
            icon: _isLocationLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Icon(
                    _userLocation != null
                        ? Icons.my_location
                        : Icons.location_searching,
                    color: _userLocation != null ? accentColor : Colors.white),
            onPressed: _fetchLocation,
            tooltip: "Update Location",
          ),
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: accentColor),
            onSelected: (Locale locale) {
              appLocale.value = locale;
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: Locale('en'), child: Text("English")),
              const PopupMenuItem(
                  value: Locale('hi'), child: Text("हिंदी (Hindi)")),
              const PopupMenuItem(
                  value: Locale('bn'), child: Text("বাংলা (Bengali)")),
              const PopupMenuItem(
                  value: Locale('ta'), child: Text("தமிழ் (Tamil)")),
              const PopupMenuItem(
                  value: Locale('te'), child: Text("తెలుగు (Telugu)")),
              const PopupMenuItem(
                  value: Locale('mr'), child: Text("मराठी (Marathi)")),
              const PopupMenuItem(
                  value: Locale('gu'), child: Text("ગુજરાતી (Gujarati)")),
              const PopupMenuItem(
                  value: Locale('kn'), child: Text("ಕನ್ನಡ (Kannada)")),
              const PopupMenuItem(
                  value: Locale('ml'), child: Text("മലയാളം (Malayalam)")),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background_stars.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
              : CustomScrollView(
                  slivers: [
                    // Search Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: TextField(
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Search events...",
                            hintStyle: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5)),
                            prefixIcon: Icon(Icons.search,
                                color: Colors.white.withValues(alpha: 0.5)),
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 0),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                    ),

                    // Calendar
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.all(16.0),
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: accentColor.withValues(alpha: 0.2)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 15,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: TableCalendar<CelestialEvent>(
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(3000, 12, 31),
                          focusedDay: _focusedDay,
                          calendarFormat: _calendarFormat,
                          selectedDayPredicate: (day) =>
                              isSameDay(_selectedDay, day),
                          eventLoader: _getEventsForDay,
                          startingDayOfWeek: StartingDayOfWeek.monday,
                          locale: locale.languageCode,
                          rowHeight: 52, // Reduced height for better density
                          daysOfWeekStyle: DaysOfWeekStyle(
                            weekdayStyle: GoogleFonts.outfit(
                                color: accentColor,
                                fontWeight: FontWeight.bold),
                            weekendStyle: GoogleFonts.outfit(
                                color: secondaryAccent,
                                fontWeight: FontWeight.bold),
                          ),
                          calendarStyle: const CalendarStyle(
                            outsideDaysVisible: false,
                          ),
                          headerStyle: HeaderStyle(
                            titleTextStyle: GoogleFonts.outfit(
                                color: textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                            formatButtonVisible: false,
                            leftChevronIcon: const Icon(Icons.chevron_left,
                                color: accentColor),
                            rightChevronIcon: const Icon(Icons.chevron_right,
                                color: accentColor),
                          ),
                          calendarBuilders: CalendarBuilders(
                            defaultBuilder: (context, day, focusedDay) {
                              return _buildCalendarCell(day,
                                  isSelected: false, isToday: false);
                            },
                            selectedBuilder: (context, day, focusedDay) {
                              return _buildCalendarCell(day,
                                  isSelected: true,
                                  isToday: isSameDay(day, DateTime.now()));
                            },
                            todayBuilder: (context, day, focusedDay) {
                              return _buildCalendarCell(day,
                                  isSelected: false, isToday: true);
                            },
                            markerBuilder: (context, day, events) {
                              return const SizedBox();
                            },
                          ),
                          onDaySelected: (selectedDay, focusedDay) {
                            if (!isSameDay(_selectedDay, selectedDay)) {
                              setState(() {
                                _selectedDay = selectedDay;
                                _focusedDay = focusedDay;
                              });
                            }
                          },
                          onPageChanged: (focusedDay) {
                            _focusedDay = focusedDay;
                            _loadEventsForMonth(focusedDay);
                          },
                        ),
                      ),
                    ),

                    // Selected Date Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(
                          _selectedDay != null
                              ? DateFormat(
                                      'EEEE, MMMM d, y', locale.languageCode)
                                  .format(_selectedDay!)
                              : AppStrings.get('selectDate'),
                          style: GoogleFonts.outfit(
                              color: accentColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(
                                  color: accentColor.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                ),
                              ]),
                        ),
                      ),
                    ),

                    // Event List
                    _buildEventListSliver(),

                    // Bottom Padding
                    const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCalendarCell(DateTime day,
      {required bool isSelected, required bool isToday}) {
    final events = _getEventsForDay(day);

    final primaryEvent = events.isNotEmpty ? events.first : null;

    const Color accentColor = Color(0xFF00E5FF);
    const Color secondaryAccent = Color(0xFFFF4081);

    Color borderColor = Colors.white.withValues(alpha: 0.1);
    Color backgroundColor = Colors.transparent;
    List<BoxShadow> shadows = [];

    if (isSelected) {
      borderColor = accentColor;
      backgroundColor = accentColor.withValues(alpha: 0.15);
      shadows = [
        BoxShadow(
            color: accentColor.withValues(alpha: 0.6),
            blurRadius: 12,
            spreadRadius: 2)
      ];
    } else if (isToday) {
      borderColor = secondaryAccent.withValues(alpha: 0.5);
      backgroundColor = secondaryAccent.withValues(alpha: 0.1);
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
        boxShadow: shadows,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: Align(
              alignment: Alignment.topRight,
              child: Text(
                '${day.day}',
                style: GoogleFonts.inter(
                  color: isSelected || isToday ? Colors.white : Colors.white70,
                  fontWeight: isSelected || isToday
                      ? FontWeight.bold
                      : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          if (primaryEvent != null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Image.asset(
                    _getImagePathForType(primaryEvent),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventListSliver() {
    final events = _getFilteredEvents();
    const Color accentColor = Color(0xFF00E5FF);

    if (events.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.nightlight_round,
                  size: 48, color: Colors.white10),
              const SizedBox(height: 10),
              Text(
                AppStrings.get('noEvents'),
                style: GoogleFonts.inter(color: Colors.white38),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final event = events[index];
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: event.isMajor
                      ? const Color(0xFFFF4081).withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
                boxShadow: event.isMajor
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFF4081).withValues(alpha: 0.2),
                          blurRadius: 10,
                          spreadRadius: 1,
                        )
                      ]
                    : [],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          CelestialEventDetailsSheet(event: event),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            _getImagePathForType(event),
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      event.title,
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.notifications_none,
                                        color: Colors.white54, size: 20),
                                    onPressed: () =>
                                        _scheduleNotification(event),
                                    tooltip: "Remind me",
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              if (event.educationalInfo.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.1)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.info_outline,
                                          size: 16, color: accentColor),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          event.educationalInfo,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            color: Colors.white70,
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        childCount: events.length,
      ),
    );
  }

  String _getImagePathForType(CelestialEvent event) {
    if (event.imagePath != null) {
      return event.imagePath!;
    }
    switch (event.type) {
      case CelestialEventType.moonPhase:
        if (event.title.toLowerCase().contains('new')) {
          return 'assets/images/moon_new.png';
        }
        return 'assets/images/moon_full.png';
      case CelestialEventType.eclipse:
        if (event.title.toLowerCase().contains('lunar')) {
          return 'assets/images/eclipse_lunar.png';
        }
        return 'assets/images/eclipse_solar.png';
      case CelestialEventType.meteorShower:
        return 'assets/images/meteor_shower.png';
      case CelestialEventType.season:
        return 'assets/images/sun_season.png';
      case CelestialEventType.conjunction:
        return 'assets/images/moon_new.png'; // Placeholder
      default:
        return 'assets/images/moon_full.png';
    }
  }
}
