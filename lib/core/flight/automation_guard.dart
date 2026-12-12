import 'flight_phase.dart';

/// Fail-closed gate for experimental automation.
/// A manifest entry alone does not prove that a control is safe or supported.
class AutomationGuard {
  const AutomationGuard();
  bool canArm({
    required bool connected,
    required bool manifestLoaded,
    required bool aircraftProfileVerified,
    required bool telemetryFresh,
    required bool userAcknowledged,
    required FlightPhase phase,
  }) {
    return connected &&
        manifestLoaded &&
        aircraftProfileVerified &&
        telemetryFresh &&
        userAcknowledged &&
        phase != FlightPhase.disconnected &&
        phase != FlightPhase.degraded &&
        phase != FlightPhase.landing;
  }
}
