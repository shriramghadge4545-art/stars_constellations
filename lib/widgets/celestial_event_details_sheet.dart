import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/celestial_event.dart';
import '../services/notification_service.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import 'package:add_2_calendar/add_2_calendar.dart';

class CelestialEventDetailsSheet extends StatefulWidget {
  final CelestialEvent event;

  const CelestialEventDetailsSheet({super.key, required this.event});

  @override
  State<CelestialEventDetailsSheet> createState() =>
      _CelestialEventDetailsSheetState();
}

class _CelestialEventDetailsSheetState
    extends State<CelestialEventDetailsSheet> {
  int? _cloudCover;
  bool _isLoadingWeather = true;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    try {
      final position = await LocationService().getCurrentLocation();
      if (position != null) {
        final cloudCover = await WeatherService().getCloudCover(
            position.latitude, position.longitude, widget.event.date);
        if (mounted) {
          setState(() {
            _cloudCover = cloudCover;
            _isLoadingWeather = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingWeather = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingWeather = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFF00E5FF);
    const Color primaryColor = Color(0xFF0B1026);

    return Container(
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: accentColor.withValues(alpha: 0.3), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header Image
          Container(
            height: 200,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(_getImagePathForType(widget.event)),
                fit: BoxFit.contain,
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Date
                  Text(
                    widget.event.title,
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, MMMM d, y').format(widget.event.date),
                    style: GoogleFonts.inter(
                      color: accentColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Weather / Visibility Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: (_cloudCover != null
                              ? _getVisibilityColor(_cloudCover!)
                              : Colors.grey)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: (_cloudCover != null
                                ? _getVisibilityColor(_cloudCover!)
                                : Colors.grey)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (_isLoadingWeather)
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        else
                          Icon(
                            _cloudCover != null
                                ? _getVisibilityIcon(_cloudCover!)
                                : Icons.cloud_off,
                            color: _cloudCover != null
                                ? _getVisibilityColor(_cloudCover!)
                                : Colors.grey,
                            size: 24,
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Stargazing Forecast",
                                style: GoogleFonts.outfit(
                                  color: _cloudCover != null
                                      ? _getVisibilityColor(_cloudCover!)
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isLoadingWeather
                                    ? "Loading forecast..."
                                    : _cloudCover != null
                                        ? _getVisibilityText(_cloudCover!)
                                        : "Weather unavailable (Check Location)",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!_isLoadingWeather && _cloudCover != null)
                          Text(
                            "${100 - _cloudCover!}% Vis",
                            style: GoogleFonts.outfit(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.event.description,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  if (widget.event.educationalInfo.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.lightbulb_outline,
                                  color: accentColor, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                "Did you know?",
                                style: GoogleFonts.outfit(
                                  color: accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.event.educationalInfo,
                            style: GoogleFonts.inter(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontStyle: FontStyle.italic,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _addToCalendar(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: accentColor,
                            side: const BorderSide(color: accentColor),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            "Add to Calendar",
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _scheduleNotification(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: Text(
                            "Set Reminder",
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCalendar(BuildContext context) async {
    final Event event = Event(
      title: widget.event.title,
      description: widget.event.description,
      location: 'Celestial Forecast',
      startDate: widget.event.date,
      endDate: widget.event.date.add(const Duration(hours: 1)),
      allDay: false,
    );

    try {
      await Add2Calendar.addEvent2Cal(event);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not launch calendar: $e")),
        );
      }
    }
  }

  Future<void> _scheduleNotification(BuildContext context) async {
    try {
      await NotificationService().scheduleNotification(
        id: widget.event.hashCode,
        title: "Upcoming: ${widget.event.title}",
        body: widget.event.description,
        scheduledDate: widget.event.getBestNotificationTime(),
      );
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Reminder set for ${widget.event.title}"),
            backgroundColor: const Color(0xFF00E5FF),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to set notification: $e")),
        );
      }
    }
  }

  String _getImagePathForType(CelestialEvent event) {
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

  Color _getVisibilityColor(int cloudCover) {
    if (cloudCover < 30) return Colors.greenAccent;
    if (cloudCover < 70) return Colors.orangeAccent;
    return Colors.redAccent;
  }

  IconData _getVisibilityIcon(int cloudCover) {
    if (cloudCover < 30) return Icons.star;
    if (cloudCover < 70) return Icons.cloud;
    return Icons.cloud_off;
  }

  String _getVisibilityText(int cloudCover) {
    if (cloudCover < 30) return "Perfect Visibility 🌟";
    if (cloudCover < 70) return "Good Visibility 🌤️";
    return "Poor Visibility ☁️";
  }
}
