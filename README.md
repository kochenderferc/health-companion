# Health Companion

A private, **on-device** iOS app to organize your whole health picture — medical history,
medications, family history, mental health, and Apple Health / Apple Watch data — and turn
it into an at-a-glance overview with trends, things to watch, and risk factors.

> ⚕️ **Informational only.** This app does not diagnose, treat, or predict disease, and is
> not a medical device or a substitute for professional care. Always talk to a clinician.

Built with **SwiftUI + SwiftData + HealthKit**, with **no backend and no network** — your
health data physically cannot leave the device.

## Screenshots

| Insights overview | Apple Watch trends |
|---|---|
| ![Overview](docs/screenshots/overview.png) | ![Health trends](docs/screenshots/health-trends.png) |

## Features

- **Records** — conditions, medications, allergies, immunizations, procedures, and family
  history, with offline **autocomplete** for common entries.
- **Medications** — dose, route, and a **frequency** model (daily / weekly / PRN / monthly),
  with optional **local reminders** that have interactive *Taken* / *Snooze* actions.
- **Journal** — fast capture with a **0–10 faces pain scale**, tags, and on-device photos.
- **Mind** — mood logging (mirrors Apple's State of Mind), **PHQ-9 / GAD-7** check-ins with
  informational bands, and always-available crisis resources.
- **Apple Health** — reads resting HR, HRV, sleep, steps, SpO₂, and more; charts trends with
  Swift Charts.
- **Insights engine** — a transparent, explainable rules engine that surfaces a *For you*
  section (trends, watch-items) and a *Things to discuss* section (risk factors). Every
  insight cites the evidence that triggered it. No diagnosis — observations only.
- **Doctor summary** — export a printable **PDF** of your records and recent observations.
- **Privacy & security** — on-device storage with file protection, Face ID / passcode lock,
  and no analytics or network access.

## Privacy

There is **no account, no server, and no networking entitlement.** All data is stored locally
in SwiftData with file protection, media is written to the app container, and HealthKit data
is read-only and never leaves the device.

## Requirements

- **Xcode 16+**, **iOS 17+**
- HealthKit and Face ID features need a **physical iPhone** (+ Apple Watch for HR/HRV/sleep).
  The Simulator runs everything else.

## Build & run

```sh
open HealthCompanion.xcodeproj
```
Pick a Simulator and press **Run** (⌘R). To run on a device, set your team under
*Target → Signing & Capabilities* and change the bundle identifier to your own.

The project uses **file-system synchronized groups**, so files added to `HealthCompanion/`
are picked up automatically. There's a `#if DEBUG` **Settings → Developer → Load sample data**
button to populate a realistic demo.

## Architecture

See [`ARCHITECTURE.md`](ARCHITECTURE.md) for the full design. Quick map:

```
HealthCompanion/
  App/           App entry, state, root gating, tab navigation
  Models/        SwiftData @Model types + versioned schema & migration plan
  Features/      One folder per area (Overview, Journal, Mind, HealthData, Records, …)
  Health/        HealthKit ingest + local notifications
  Support/       Reusable UI, autocomplete, reference data, sample data
```

## Roadmap / ideas

- Proper schema migration stages as the model evolves
- Home Screen widget (today's meds + latest insight)
- Tap-through insight detail views; 7/30/90-day chart ranges
- Optional encrypted iCloud backup (currently device-only by design)
- JSON backup export/import

## Disclaimer

This software is provided for **informational and educational purposes only**. It is not
intended to diagnose, treat, cure, or prevent any disease, is **not a medical device**, and
does not replace professional medical advice. If you may be experiencing a medical emergency,
call your local emergency number.

## License

[MIT](LICENSE).
