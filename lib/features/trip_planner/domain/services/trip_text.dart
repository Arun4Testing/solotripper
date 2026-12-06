import 'package:solo_traveller_planner/core/constants/app_constants.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/features/trip_planner/domain/entities/trip_plan.dart';

/// Plain-text version of the plan for WhatsApp / share sheet.
String buildShareText(TripPlan p, {String? weatherSummary}) {
  final b = p.budget;
  return [
    '✈️ ${p.source.name} → ${p.destination.name}',
    '📅 ${fmtDate(p.startDate)} – ${fmtDate(p.endDate)} (${p.days} days, ${p.style.label})',
    '',
    '💰 Approx. budget: ${inr(b.total)}',
    '• Travel: ${inr(b.travel)}',
    '• Stay: ${inr(b.stay)}',
    '• Food: ${inr(b.food)}',
    '• Local transport: ${inr(b.localTransport)}',
    if (weatherSummary != null) ...['', '🌤️ Weather: $weatherSummary'],
    '',
    'Planned with ${AppConstants.appName}',
  ].join('\n');
}
