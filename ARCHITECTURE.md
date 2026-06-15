# Personal Health Companion — Architecture & Roadmap

> **Status:** Planning (prototype)
> **Platform:** iOS (native SwiftUI)
> **Privacy model:** On-device only — no network, no backend, no telemetry
> **Date:** 2026-06-02

---

## 1. Vision

A single iOS app where one person can capture their **complete health picture** — medical
history, medications, family history, and live Apple Watch / Apple Health data — plus an
ongoing **journal** of notes, photos, and pain levels. On top of that data sits an
**on-device insight layer** that surfaces an at-a-glance overview, flags risk factors,
points out trends worth watching, and answers "how am I doing?"

### Guiding principles
1. **The phone is the database.** All data lives on-device. Nothing is uploaded, ever.
2. **Informational, not diagnostic.** The app describes patterns and surfaces questions to
   ask a clinician. It never diagnoses, never tells you to start/stop treatment. (This
   framing keeps a future version out of medical-device regulation and is just safer.)
3. **Capture should be effortless.** If logging a symptom takes more than ~10 seconds,
   people stop doing it. Fast capture is a first-class feature, not an afterthought.
4. **Explainable insights.** Every flag or trend links back to the specific data that
   triggered it. No black-box "scores" the user can't interrogate.

---

## 2. Scope

### In scope (prototype)
- Manual entry of medical history, medications, family history
- **Mental health: mood/State-of-Mind logging, screening check-ins (PHQ-9/GAD-7 style),
  triggers, and mood↔vitals/sleep correlations**
- HealthKit read integration (Watch + Health app metrics)
- Journal: notes + photos + pain scale, timestamped & taggable
- On-device overview dashboard
- Rule-based risk flags + trend detection
- Local notifications (medication reminders, "log your day", mood check-ins)

### Explicitly out of scope (for now)
- Any networking / cloud / account system
- Sharing/export to providers (later: PDF export is the natural first step)
- HealthKit **write** (we only read)
- Multi-user / family accounts
- Cloud AI narrative generation (revisit if you later choose the hybrid model)

---

## 3. Tech stack

| Concern              | Choice                          | Why |
|----------------------|---------------------------------|-----|
| UI                   | SwiftUI                         | Modern, fast to iterate, great for forms/dashboards |
| Persistence          | SwiftData                       | First-party, Swift-native, encrypts at rest with file protection |
| Health data          | HealthKit (read-only)           | Only way to get Watch/Health metrics |
| On-device ML         | Core ML + Create ML (optional)  | For trend/anomaly models if rules aren't enough |
| Charts               | Swift Charts                    | Native, no dependency |
| Photos               | PhotosUI + local file store     | Images stored in app container, referenced by SwiftData |
| Notifications        | UserNotifications               | Med reminders, journaling nudges |
| Min iOS target       | iOS 17+                         | SwiftData + Swift Charts require it |

**No third-party dependencies** in the prototype. Keeps the privacy story airtight and
the build simple.

---

## 4. Data model (SwiftData)

High-level entities. Field lists are representative, not final.

```
Person (singleton — the app user)
  ├─ dateOfBirth, sexAtBirth, heightHistory[], bloodType?
  └─ relationships to everything below

Condition                      // medical history
  ├─ name, icd10?, status {active, resolved, chronic}
  ├─ onsetDate?, resolvedDate?, notes
  └─ severity?

Surgery / Procedure
  ├─ name, date, notes

Allergy
  ├─ substance, reaction, severity {mild, moderate, severe}

Immunization
  ├─ name, date, doseNumber?

Medication
  ├─ name, dose, unit, route
  ├─ schedule (RRULE-like: times/day, days, with-food?)
  ├─ startDate, endDate?, isActive
  ├─ reason (→ optional link to Condition)
  └─ adherenceLog[] (taken/skipped timestamps)

FamilyMember
  ├─ relation {parent, sibling, grandparent, …}, sexAtBirth, alive?
  └─ familyConditions[]  // condition name + ageOfOnset?

JournalEntry
  ├─ timestamp, title?, body
  ├─ painScale (0–10, optional)
  ├─ mood?, tags[]   // e.g. "migraine", "post-workout"
  ├─ photos[] (file refs)
  └─ linkedMetrics?  // snapshot of relevant HealthKit values at entry time

MoodEntry                      // mental health — lightweight, frequent
  ├─ timestamp, valence (-1…+1), labels[] {anxious, calm, low, …}
  ├─ associations[] {work, sleep, health, family, …}
  ├─ note?
  └─ healthKitSynced?          // mirrors Apple's State of Mind where possible

Screening                      // periodic mental-health check-ins
  ├─ instrument {PHQ9, GAD7, custom}, takenAt
  ├─ responses[], totalScore
  └─ band (informational only, e.g. "minimal / mild / moderate")
                               // framed as "share with your doctor", never a diagnosis

HealthSample (cache of HealthKit reads)
  ├─ type {heartRate, hrv, restingHR, steps, sleep, spo2, ecg, …}
  ├─ value, unit, startDate, endDate, source
  └─ (we cache summaries; HealthKit remains source of truth)

Insight (generated, not user-entered)
  ├─ kind {riskFactor, trend, watchItem, reminder}
  ├─ title, explanation, severity
  ├─ evidence[]  // references to the samples/entries that triggered it
  └─ generatedAt, dismissed?
```

**Photos & media:** stored as files in the app's container (with iOS file protection),
referenced by path in SwiftData — never blobbed into the database.

---

## 5. Feature modules

### 5.1 Profile & medical history
Forms for conditions, surgeries, allergies, immunizations. Emphasis on **fast structured
entry** with free-text fallback. A searchable common-conditions list speeds entry without
needing a network medical dictionary (we ship a bundled list).

### 5.2 Medications
- List of active/past meds with schedule
- Local notification reminders per dose
- One-tap "taken / skipped" → builds an adherence log
- Drug-interaction checks are **deliberately deferred** — doing this safely needs a
  licensed drug database. For the prototype we note interactions as a "discuss with
  pharmacist" prompt rather than asserting them.

### 5.3 Family history
Lightweight family tree (relation + conditions + age of onset). This feeds the risk layer
— e.g. early-onset cardiac or certain cancers in first-degree relatives are well-known
risk signals worth surfacing as "mention to your doctor" items.

### 5.4 Apple Health / Watch ingest
- Request read authorization for a defined metric set
- Background-ish refresh (HKObserverQuery / anchored queries) to keep summaries current
- Cache daily/period summaries for fast dashboard + trend math
- Metrics: resting HR, HR, HRV, sleep, steps/activity, SpO₂, respiratory rate, ECG
  classifications, weight, blood pressure (if logged), cycle data (optional)
- **Mental-health metrics: State of Mind (iOS 17+ `HKStateOfMind`), mindful minutes**

### 5.5 Journal / symptom log
- Big, fast "new entry" button → body text, **0–10 pain slider**, mood, tags, photos
- Optional auto-attach of current vitals at time of entry
- Timeline + filter by tag (e.g. see every "migraine" entry and its pain trend)

### 5.6 Insights / overview (the headline feature)
See section 6.

### 5.7 Mental health & mood
- **Fast mood capture** — valence slider + emotion labels + "what's contributing" tags,
  mirroring Apple's State of Mind so it can sync from / feel native to Health.
- **Periodic check-ins** — optional PHQ-9 / GAD-7 style questionnaires. Scores are shown
  as informational bands with an explicit "this is a screening tool to share with your
  doctor, not a diagnosis" frame.
- **Correlations** — surface links the user can act on: mood vs. sleep, mood vs. resting
  HR/HRV, mood vs. medication adherence, mood vs. journal pain entries.
- **Crisis safety rail** — if entries/screening indicate acute distress, prominently
  surface crisis resources (e.g. 988 Suicide & Crisis Lifeline in the US) and *never*
  attempt to counsel or diagnose. This is a hard-coded, always-available path.

---

## 6. On-device intelligence layer

Since we're on-device-only and prototyping, the engine is a **deterministic rules engine
first**, with an optional **Core ML layer** later. Everything is explainable.

### Tier 1 — Rules engine (build first)
A library of small, transparent rules. Examples (illustrative, to be reviewed):
- **Risk factors:** first-degree relative with early cardiac event; BMI trend; resting HR
  trending up over weeks; multiple meds with overlapping sedative effects (flag for
  pharmacist review, not asserted).
- **Trends:** "resting HR up 8 bpm vs your 90-day baseline"; "sleep down 1.4h this week";
  "pain entries tagged 'back' rising over 30 days."
- **Watch items:** lapsed medication adherence; overdue immunization based on date gaps;
  symptom + vital correlations (e.g. low SpO₂ readings clustered with "shortness of
  breath" journal tags).

Each rule outputs an `Insight` with: title, plain-language explanation, severity, and
**links to the evidence**. Rules are data-driven (a config) so they're easy to audit/tune.

### Tier 2 — On-device statistical models (optional, later)
- Baseline + anomaly detection per metric (rolling mean/stddev, robust z-scores)
- Simple forecasting (trend extrapolation) for "things to look out for"
- Optionally a Create ML model trained offline and bundled

### Always-on safety rails
- Insights are phrased as observations + "consider discussing with your doctor."
- Hard-coded **"seek care now" guidance** for clearly urgent patterns (e.g. ECG flagged
  afib by Apple, very low SpO₂) — pointing to professional care, never self-treatment.
- **Mental-health crisis resources** (e.g. 988) surfaced on acute-distress signals; the
  app never counsels or diagnoses, only routes to professional help.
- A persistent disclaimer; never the words "diagnosis," "you have," or treatment commands.

---

## 7. Privacy & security

- **No networking entitlement at all** in the prototype → data physically can't leave.
- SwiftData store + media files protected with `.completeFileProtection`.
- Face ID / passcode gate on app open (LocalAuthentication).
- HealthKit data is read on demand; we cache only what the dashboard needs.
- No analytics, no crash reporting SDKs.
- (Future, if you add iCloud/export: explicit opt-in, encrypted, with a clear data map.)

---

## 8. Suggested screen map

```
Tab bar:
  • Overview      → insights, key vitals, "watch items", today's meds, mood trend
  • Journal       → timeline, quick-add, photo/pain capture
  • Mind          → mood capture, screenings, mood↔health correlations, crisis resources
  • Health Data   → charts from HealthKit, trends
  • Records       → medical history, meds, allergies, immunizations, family
  • Settings      → privacy, Face ID, notifications, disclaimers, export (later)
```

---

## 9. Roadmap (phased)

**Phase 0 — Foundations**
- Xcode project, app scaffold, tab navigation
- SwiftData models + Face ID gate + disclaimer flow

**Phase 1 — Manual data capture**
- Records module (history, meds, allergies, immunizations, family)
- Journal with pain scale + photos + tags
- Mind module: mood capture + screenings + crisis resources

**Phase 2 — HealthKit**
- Read authorization, metric ingest, caching, Swift Charts dashboards

**Phase 3 — Insights v1 (rules engine)**
- Rule library + Insight generation + Overview dashboard
- Medication reminders & adherence

**Phase 4 — Polish & explore**
- Trend/anomaly stats (Tier 2), PDF export, refinement

---

## 10. Open questions / decisions to revisit
1. **Drug interactions** — leave as "ask your pharmacist," or invest in a bundled licensed
   dataset? (Licensing + safety implications.)
2. **Forecasting** — how far do we lean into "predictions" vs. staying with observed
   trends? (Bolder is fine for a personal prototype; rein in before any public release.)
3. **iCloud backup** — pure on-device means a lost phone = lost data. Add encrypted iCloud
   sync later? (Opt-in.)
4. **Bundled medical reference lists** — source for common conditions/meds autocomplete.

---

## 11. Known risks
- **HealthKit on Simulator is limited** — real testing needs a physical iPhone + Watch.
- **Background HealthKit refresh** has OS constraints; expect "fresh-on-open" + periodic.
- **Scope creep** — this app *wants* to become an EHR. Phasing keeps it shippable.
- **Insight quality** — rules are only as good as their tuning; needs real data to refine.
