# Co-Pilot architecture

## Product direction

Co-Pilot is a cross-platform Flutter application. Dart owns the shared UI,
flight state, protocol client and safety policy. Platform-specific adapters
may be added only when Android/iOS lifecycle or networking behaviour requires
native integration.

## Connection model

- Connect API v2 is a local TCP protocol on port 10112.
- The app starts with 127.0.0.1 for same-device testing.
- The user can enter a host manually for a second-device development setup.
- UDP discovery on port 15000 may be added as a separate opt-in diagnostic.
- The manifest is authoritative for IDs and data types; IDs must never be
  assumed stable across aircraft.
- TCP is a byte stream: frame parsing must handle partial and coalesced reads.
- Commands do not provide success acknowledgements. Verify effects by
  reading back relevant state.

## Flight-control architecture (planned)

1. Telemetry sampler: request only required state values.
2. Aircraft profile registry: verified state paths, units, ranges and
   command semantics for a specific simulator aircraft/version.
3. Flight phase detector: disconnected, preflight, taxi, takeoff, climb,
   cruise, descent, approach, landing, taxi-in and complete.
4. Guidance planner: route progress, speed/altitude targets and descent plan.
5. Control adapter: native autopilot modes first; joystick inputs only when
   required and independently tested.
6. Safety supervisor: freshness, bounds, mode confirmation, rate limiting,
   manual takeover and fail-closed behaviour.
7. Event engine: phase changes and local notifications.

## Important limitations

The Connect API exposes simulator states and commands, not a universal
aircraft-independent autopilot. Aircraft profiles and control behaviours
must be tested individually. A manifest entry does not prove that a command
accepts arbitrary parameters or that an aircraft supports a feature.

Same-device loopback is not explicitly guaranteed by the published
documentation. The first device test must confirm whether Infinite Flight's
Connect server accepts 127.0.0.1 from a second Android app process. If it
does not, investigate the simulator's local bind address and Android network
isolation before designing a workaround.

## iOS

Flutter keeps the product UI and most protocol code portable. iOS networking,
local-network privacy prompts, background execution and simulator app
availability must be validated separately. Android support is the first
delivery target; iOS is a compatibility target, not a promise of equivalent
background behaviour.
