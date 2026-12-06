import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/city.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/services/trip_links.dart';

import '../helpers/fakes.dart';

void main() {
  final plan = samplePlan(
    start: DateTime(2026, 12, 10),
    end: DateTime(2026, 12, 12),
  );

  group('REQ 3 · open the destination in Google Maps', () {
    final uri = TripLinks.maps(plan);

    test('is the Google Maps search URL', () {
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
    });

    test('uses the Maps URL API and the destination (city, country)', () {
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['query'], 'Bengaluru, India');
    });
  });

  group('REQ 3 · flight search with source and destination pre-filled', () {
    final uri = TripLinks.flights(plan);

    test('is a Google Flights URL', () {
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/travel/flights');
    });

    test('contains source, destination and both dates', () {
      final q = uri.queryParameters['q']!;
      expect(q, contains('Chennai'));
      expect(q, contains('Bengaluru'));
      expect(q, contains('2026-12-10'));
      expect(q, contains('2026-12-12'));
    });
  });

  group('REQ 3 · train search with source and destination pre-filled', () {
    final uri = TripLinks.trains(plan);

    test('is an https search URL', () {
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/search');
    });

    test('asks for trains from source to destination on the start date', () {
      expect(
        uri.queryParameters['q'],
        'trains from Chennai to Bengaluru on 2026-12-10',
      );
    });
  });

  group('REQ 3 · hotel search for the destination and dates', () {
    final uri = TripLinks.hotels(plan);

    test('is a Booking.com search URL', () {
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.booking.com');
      expect(uri.path, '/searchresults.html');
    });

    test('has destination, check-in and check-out pre-filled', () {
      expect(uri.queryParameters['ss'], 'Bengaluru, India');
      expect(uri.queryParameters['checkin'], '2026-12-10');
      expect(uri.queryParameters['checkout'], '2026-12-12');
    });

    test('is for one solo traveller in one room', () {
      expect(uri.queryParameters['group_adults'], '1');
      expect(uri.queryParameters['no_rooms'], '1');
    });
  });

  group('REQ 3 · share through WhatsApp', () {
    test('is a wa.me link', () {
      final uri = TripLinks.whatsapp('hello');
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/');
    });

    test('the message survives URL encoding (emoji, newlines, & # ₹)', () {
      const text = '✈️ Chennai → Bengaluru\n💰 ₹8,910 & more #1\nPlanned with app';
      final uri = TripLinks.whatsapp(text);
      expect(uri.queryParameters['text'], text);
      expect(uri.toString(), isNot(contains('\n')));
      expect(uri.toString(), isNot(contains(' ')));
    });
  });

  group('REQ 3 · links stay valid for awkward city names', () {
    const awkward = City(name: 'Delhi & NCR', country: 'India', lat: 28.6, lng: 77.2);
    const accented = City(name: 'São Paulo', country: 'Brazil', lat: -23.5, lng: -46.6);

    test('ampersand and spaces are encoded, not lost', () {
      final p = samplePlan(destination: awkward);
      expect(TripLinks.maps(p).queryParameters['query'], 'Delhi & NCR, India');
      expect(TripLinks.hotels(p).queryParameters['ss'], 'Delhi & NCR, India');
      expect(TripLinks.maps(p).toString(), isNot(contains(' ')));
    });

    test('accented characters round-trip', () {
      final p = samplePlan(destination: accented);
      expect(TripLinks.maps(p).queryParameters['query'], 'São Paulo, Brazil');
    });

    test('every generated link is an https URL without raw whitespace', () {
      final links = [
        TripLinks.maps(plan),
        TripLinks.flights(plan),
        TripLinks.trains(plan),
        TripLinks.hotels(plan),
        TripLinks.whatsapp('hi there'),
      ];
      for (final u in links) {
        expect(u.scheme, 'https');
        expect(u.toString(), isNot(matches(RegExp(r'\s'))));
      }
    });
  });
}
