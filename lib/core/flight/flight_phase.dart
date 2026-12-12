enum FlightPhase {
  disconnected, connected, preflight, taxiOut, takeoff, climb, cruise,
  descent, approach, landing, taxiIn, complete, degraded,
}
extension FlightPhaseLabel on FlightPhase {
  String get label => switch (this) {
    FlightPhase.disconnected => 'Disconnected',
    FlightPhase.connected => 'Connected',
    FlightPhase.preflight => 'Preflight',
    FlightPhase.taxiOut => 'Taxi out',
    FlightPhase.takeoff => 'Takeoff',
    FlightPhase.climb => 'Climb',
    FlightPhase.cruise => 'Cruise',
    FlightPhase.descent => 'Descent',
    FlightPhase.approach => 'Approach',
    FlightPhase.landing => 'Landing',
    FlightPhase.taxiIn => 'Taxi in',
    FlightPhase.complete => 'Complete',
    FlightPhase.degraded => 'Degraded',
  };
}
