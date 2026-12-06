# Solo Traveller Planner

Enter a source city, destination city, travel dates and style (Budget / Standard / Comfort).
The app geocodes both cities, estimates a budget, shows the destination's forecast, and hands off
to Google Maps, flight/train search, hotel search and WhatsApp / the share sheet.
Plans can be saved locally and reopened.

## Setup
```bash
flutter create --org com.yourname --project-name solo_traveller_planner solo_traveller_planner
cd solo_traveller_planner
# copy lib/, test/ and this README over the generated ones
flutter pub add flutter_bloc equatable dio get_it shared_preferences url_launcher share_plus intl
# edit android/app/src/main/AndroidManifest.xml (see below)
flutter test
flutter run
flutter build apk --release    # build/app/outputs/flutter-apk/app-release.apk
```
Needs Flutter 3.x with Dart 3 (sealed classes, patterns). **No API keys required.**

### Android manifest
```xml
<!-- direct child of <manifest>, release builds have no INTERNET permission without it -->
<uses-permission android:name="android.permission.INTERNET"/>

<!-- direct child of <manifest>, needed by url_launcher on Android 11+ -->
<queries>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
  <package android:name="com.whatsapp"/>
</queries>
```

## Architecture
Feature-first Clean Architecture; state management is **BLoC** (events in, states out).

```
lib/
├── core/
│   ├── constants/   API URLs, timeouts, road factor, forecast window, storage key
│   ├── network/     Dio client, DioException mapping, guardCall (exceptions → Failure)
│   ├── error/       exceptions + failures
│   ├── services/    ExternalLauncher (url_launcher + share_plus)
│   ├── theme/       light / dark Material 3 theme
│   ├── utils/       formatters, validators
│   └── di/          get_it wiring
├── features/
│   ├── trip_planner/   data (geocoding) · domain (entities, BudgetCalculator, TripLinks, use case)
│   │                   presentation (TripPlannerBloc, TripActionsBloc, home + plan pages)
│   ├── weather/        data (Open-Meteo forecast) · domain (GetForecast) · presentation (WeatherBloc, card)
│   └── saved_trips/    data (SharedPreferences) · domain (get/save/delete) · presentation (SavedTripsBloc, list page)
└── main.dart
```
Dependency rule: presentation → domain ← data. `saved_trips` depends on `trip_planner`'s `TripPlan`
entity (it stores plans); `weather` is independent and receives plain lat/lng/dates.

| BLoC | Events | States |
|------|--------|--------|
| TripPlannerBloc | PlanTripSubmitted | Initial, Loading, Success(plan), Failure(message) |
| WeatherBloc | WeatherRequested | Initial, Loading, Loaded(forecast), Failure(message) |
| TripActionsBloc | TripActionRequested(action, plan) | error + stamp (one-off failures) |
| SavedTripsBloc | SavedTripsRequested, SavedTripSaved, SavedTripDeleted | status, trips, message, feedback |


## Budget Calculation

The app estimates the total trip budget using the straight-line distance between the source and destination, adjusted for real road/rail routes, along with the trip duration and selected travel style.

The estimate is **per person** and assumes a round trip.

### Inputs

| Input | Description |
|---|---|
| Source city | Starting location |
| Destination city | Travel destination |
| Travel dates | Used to calculate the number of trip days |
| Travel style | Budget, Standard, or Comfort |

### Estimation Logic

1. Calculate the straight-line distance between the source and destination using the **Haversine formula**.
2. Multiply the straight-line distance by **1.3** to approximate the actual road or rail distance.
3. Calculate round-trip travel cost using the selected travel style’s per-km rate.
4. Calculate hotel stay cost for `days − 1` nights.
5. Calculate food and local transport costs for all trip days.
6. Round each cost component to the nearest ₹10.
7. Add all components to get the estimated total budget.
8. Display the final estimated budget with an additional 15% uncertainty buffer to account for variations in actual travel expenses.

### Formula

```text
straight_line_km = haversine(source, destination)

distance_km = straight_line_km × 1.3

travel = distance_km × rate_per_km × 2

nights = max(days - 1, 0)

stay = nights × stay_rate

food = days × food_rate

local_transport = days × local_rate

travel = round_to_nearest_10(travel)
stay = round_to_nearest_10(stay)
food = round_to_nearest_10(food)
local_transport = round_to_nearest_10(local_transport)

base_budget = travel + stay + food + local_transport

total_budget = round(base_budget × 1.15)
```

The Haversine formula calculates the great-circle distance between two geographic coordinates. The additional 1.3 factor accounts for the fact that roads and railway routes are usually longer than a direct line between two cities.

### Travel Style Rates

| Style | Travel rate | Stay per night | Food per day | Local transport per day |
|---|---:|---:|---:|---:|
| Budget | ₹2/km | ₹800 | ₹400 | ₹200 |
| Standard | ₹3.5/km | ₹2,000 | ₹800 | ₹500 |
| Comfort | ₹6/km | ₹5,000 | ₹1,800 | ₹1,200 |

### Example

For a 4-day Budget trip where the calculated road/rail distance is 400 km:

```text
travel = 400 × 2 × 2 = ₹1,600
stay = (4 - 1) × 800 = ₹2,400
food = 4 × 400 = ₹1,600
local_transport = 4 × 200 = ₹800

base_budget = ₹1,600 + ₹2,400 + ₹1,600 + ₹800

base_budget = ₹6,400

buffer = ₹6,400 × 0.15 = ₹960

total_budget = ₹6,400 + ₹960

total_budget = ₹7,360
Estimated Budget: ₹7,360
```

### Assumptions

- The budget estimate is for **one person**.
- The travel rate is a **one-way per-km rate**, so it is multiplied by 2 for a round trip.
- The trip includes both departure and return days.
- Hotel stay is calculated for `days − 1` nights.
- Food and local transport are calculated for every trip day.
- The rates are flat average values for Indian travel and do not account for seasonal pricing, flight fares, hotel availability, tolls, sightseeing tickets, or personal spending.
- The final displayed budget includes an additional 15% estimation buffer applied to the combined expense total. This is an assumed buffer, not a live price prediction.

## External apps (url_launcher, external application mode)
- Maps: `google.com/maps/search/?api=1&query=<destination>`
- Flights: Google Flights query with source, destination and dates
- Trains: Google search for trains that day (IRCTC has no pre-filled deep link)
- Hotels: Booking.com with destination, check-in, check-out
- Share: WhatsApp (`wa.me/?text=`) and the system share sheet (`share_plus`)

## Weather
Open-Meteo (free, no key). Forecasts cover about 16 days; trips beyond that are clipped and a note is
shown. A weather failure shows a retry button and never blocks the plan. Weather is not saved with
a trip because stored forecasts go stale; reopening a saved trip fetches it fresh.

## Error handling
Dio errors → typed exceptions → `Failure` (no internet, timeout, city not found, server error,
cache error, validation). Every failure becomes a user-readable message in a BLoC state.

## Tests
`flutter test`: budget calculator, plan generation + validation, forecast window clipping,
TripPlannerBloc state sequences.

## Known limitations
See the "not covered" list: static rates (no live prices), first geocoding match is used, always a
round trip for one traveller, no iOS setup, links open search pages rather than guaranteed pre-filled forms.
