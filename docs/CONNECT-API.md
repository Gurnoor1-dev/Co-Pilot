# Infinite Flight Connect API v2 notes

Official documentation:
https://infiniteflight.com/guide/developer-reference/connect-api/connect-api

## Setup

In Infinite Flight, enable Settings > General > Enable Infinite Flight Connect.
Connect API v2 uses TCP port 10112. The API is disabled by default and does not
require an API key.

## Wire protocol

Each request begins with a 32-bit little-endian ID and a one-byte boolean
indicating whether data follows.

- Get state: ID + 0
- Run command: command ID + 0
- Set state: ID + 1 + encoded value
- Request manifest: -1 + 0

Responses contain a 32-bit little-endian ID, a 32-bit little-endian payload
length and that many payload bytes. Manifest payloads contain a 32-bit
little-endian string length followed by UTF-8 manifest text. State data types
are defined by the live manifest.

The current client serializes individual pending requests by state ID and
parses complete frames from the TCP byte stream. Commands have no positive
acknowledgement; state read-back is required to verify effects.

## Safety constraints

- Never assume a state/command ID from another aircraft.
- Never assume a command is parameterizable just because it appears in the
  manifest.
- Do not issue toggles repeatedly to force a desired state.
- Read the current state first, issue a supported action, then read back.
- Treat disconnects, malformed frames and stale telemetry as automation lock.
- ATC features are deliberately out of scope for this release.
