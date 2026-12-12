<div align="center">
<img src="assets/readme/copilot-banner.svg" alt="Co-Pilot — your flight, under control" width="100%"/>
<h1>Co-Pilot</h1>
<h3>Your flight, under control.</h3>
<p>A beautifully minimal, cross-platform companion for <strong>Infinite Flight</strong> — built by <strong>Gurnoor</strong>.</p>
<a href="../../actions/workflows/android-apk.yml"><img src="https://img.shields.io/badge/Android-APK%20build-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android APK workflow"/></a>
<a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-Cross--platform-45D1FD?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/License-Co--Pilot%20Custom-8B7CFF?style=for-the-badge" alt="Custom licence"/></a>
<p><strong>Android first · iOS-ready architecture · ATC intentionally out of scope</strong></p>
</div>

---

## ✦ The idea

Co-Pilot is being designed to become an intelligent virtual flight companion: it connects locally to Infinite Flight, understands the active aircraft and flight state, and will progressively grow into a safety-supervised autonomous simulator pilot.

The goal is not another cluttered cockpit dashboard. It is a calm, modern control room that makes complex flight automation feel effortless.

<img src="assets/readme/architecture.svg" alt="Co-Pilot architecture" width="100%"/>

## ✈️ Product roadmap

| Capability | Status |
|---|---|
| Flutter cross-platform foundation | 🟢 Implemented |
| Connect API v2 TCP client | 🟢 Initial implementation |
| Live aircraft manifest discovery | 🟢 Initial implementation |
| Same-device Android loopback test | 🟡 Needs device validation |
| Live telemetry dashboard | 🟡 In progress |
| Aircraft-specific capability profiles | ⚪ Planned |
| Flight phase detection | ⚪ Planned |
| Managed climb and cruise | ⚪ Planned |
| Descent and approach planning | ⚪ Planned |
| ILS/APPR automation | ⚪ Planned, aircraft-dependent |
| Autonomous taxi and takeoff | ⚪ Research and validation |
| ATC assistant | ⏸ Intentionally excluded |

> **Honest status:** The current build is a connection and UI foundation. It does not yet autonomously fly an aircraft. Flight-control automation will remain locked until aircraft-specific controls and safety checks are verified in the simulator.

## 🎨 The experience

- Dark, minimalist interface with vivid aviation-inspired gradients.
- Clear connection status and aircraft telemetry.
- Large, glanceable flight metrics.
- Aircraft capability and automation status.
- Responsive layouts for phones and tablets.
- Shared Flutter UI for Android and future iOS support.

## 📱 Build an Android APK

Every push, pull request and manual workflow run can build an APK.

1. Open the repository's Actions tab.
2. Select Android APK.
3. Open the latest successful workflow run.
4. Download the co-pilot-android artifact.
5. Extract the ZIP and install app-release.apk on Android.

The workflow generates the Flutter Android/iOS platform folders, runs static analysis and tests, then builds the release APK.

## 🧰 Run locally

Install the Flutter stable SDK, Android Studio and Android SDK.

~~~bash
git clone https://github.com/Gurnoor1-dev/Co-Pilot.git
cd Co-Pilot
flutter create --platforms=android,ios --org com.gurnoor.copilot --project-name co_pilot --no-pub .
flutter pub get
flutter analyze
flutter test
flutter run
~~~

In Infinite Flight, enable Settings > General > Enable Infinite Flight Connect. Co-Pilot initially tries 127.0.0.1:10112. Same-device access must be validated on the target Android build; if loopback is unavailable, the connection layer needs a platform-specific investigation.

## 🧭 Engineering principles

1. **Manifest-first:** resolve state and command IDs from the connected aircraft.
2. **Verify every action:** Connect commands do not return a success acknowledgement.
3. **Fail closed:** stale telemetry, unknown aircraft profiles or lost connections lock automation.
4. **Native autopilot first:** prefer supported simulator autopilot modes over continuous joystick injection.
5. **Aircraft-specific:** never assume one aircraft's controls work on another.
6. **No real aircraft:** this is an experimental simulator companion only.

## 🗺️ Project structure

~~~text
lib/
  core/
    connect/       # Connect API v2 protocol and manifest
    flight/        # Flight phases and safety gates
  features/
    dashboard/     # Minimalist flight dashboard
test/              # Protocol and safety tests
docs/              # Architecture and API notes
.github/workflows/ # Android APK and iOS compatibility builds
assets/readme/     # Project visuals
~~~

## 🤝 Contributions

Issues and pull requests are welcome. Please read CONTRIBUTING.md and the custom licence before contributing. Contributions are reviewed by Gurnoor and are not automatically accepted.

## ⚖️ Licence & ownership

Copyright © 2026 **Gurnoor**. All rights reserved.

This repository uses the **Co-Pilot Custom Source-Available License 1.0**. Source visibility does not mean unrestricted permission to copy, redistribute, commercially exploit or publish derivative products. This is not an OSI-approved open-source licence. See LICENSE.

Infinite Flight is a trademark of its respective owner. Co-Pilot is an independent community project and is not affiliated with or endorsed by Infinite Flight.

---

<div align="center">
<strong>CO-PILOT</strong> · Built with care by <strong>Gurnoor</strong> ✦
</div>
