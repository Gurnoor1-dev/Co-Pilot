# Contributing to Co-Pilot

Co-Pilot is maintained by **Gurnoor**.

## Current project status

This repository is an early engineering foundation. The current app can
connect to a configured Connect API v2 endpoint, request its manifest and
display discovered state/command counts. It does not yet fly an aircraft.

## Before opening a pull request

1. Open an issue describing the change and intended behaviour.
2. Keep platform-specific networking behind the core Connect client.
3. Never hardcode Connect state or command IDs; resolve them from the live
   aircraft manifest.
4. Treat simulator values as untrusted input and validate lengths/types.
5. Never enable flight-control writes for an aircraft without a reviewed
   aircraft profile and repeatable simulator tests.
6. Run flutter analyze and flutter test.
7. Update documentation and tests for behavioural changes.

## Contribution terms

By submitting a pull request, you confirm that you have the right to submit
the contribution and agree to the contribution grant in the repository's
Co-Pilot Custom Source-Available License. You retain ownership of your work.
Do not submit code, assets or documentation copied from projects whose
licenses do not permit the intended use.

## Safety

Co-Pilot is for the Infinite Flight simulator only. Do not adapt it for
real-world aircraft. Automation must fail closed when telemetry is stale,
the connection is lost, an aircraft profile is unknown, or a required state
cannot be verified.
