import 'package:co_pilot/core/flight/automation_guard.dart';
import 'package:co_pilot/core/flight/flight_phase.dart';
import 'package:flutter_test/flutter_test.dart';
void main() {
  const guard = AutomationGuard();
  test('fails closed without a verified aircraft profile', () {
    expect(guard.canArm(
      connected: true, manifestLoaded: true, aircraftProfileVerified: false,
      telemetryFresh: true, userAcknowledged: true, phase: FlightPhase.cruise,
    ), isFalse);
  });
  test('does not arm in degraded or landing phases', () {
    for (final phase in [FlightPhase.degraded, FlightPhase.landing]) {
      expect(guard.canArm(
        connected: true, manifestLoaded: true, aircraftProfileVerified: true,
        telemetryFresh: true, userAcknowledged: true, phase: phase,
      ), isFalse);
    }
  });
}
