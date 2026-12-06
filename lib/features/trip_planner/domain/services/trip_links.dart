import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

/// URLs used for external app integration.
class TripLinks {
  TripLinks._();

  static Uri maps(TripPlan p) => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': p.destination.label,
  });

  static Uri flights(TripPlan p) =>
      Uri.https('www.google.com', '/travel/flights', {
        'q':
            'Flights from ${p.source.name} to ${p.destination.name} '
            'on ${fmtIso(p.startDate)} through ${fmtIso(p.endDate)}',
      });

  // IRCTC has no pre-filled deep link; this search surfaces train options instead.
  static Uri trains(TripPlan p) => Uri.https('www.google.com', '/search', {
    'q':
        'trains from ${p.source.name} to ${p.destination.name} on ${fmtIso(p.startDate)}',
  });

  static Uri hotels(TripPlan p) =>
      Uri.https('www.booking.com', '/searchresults.html', {
        'ss': p.destination.label,
        'checkin': fmtIso(p.startDate),
        'checkout': fmtIso(p.endDate),
        'group_adults': '1',
        'no_rooms': '1',
      });

  static Uri whatsapp(String text) => Uri.https('wa.me', '/', {'text': text});
}
