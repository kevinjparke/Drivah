# Drivah

An iOS app for learning Saskatchewan road rules and preparing for the SGI knowledge test.

## What it does

Drivah covers the full SGI driver's handbook across 14 categories with over 115 questions. Content is split into four modes:

- **Study** — Swipeable flashcards with tap-to-flip. Mark cards as learned to track progress per category.
- **Quiz** — Multiple choice questions drawn from any category in random order. Results are scored against the 80% SGI pass threshold.
- **Signs** — A searchable reference library of all 74 road signs from the handbook, grouped by type (Regulatory, Warning, Information), with descriptions and test tips.
- **Progress** — A chart of your quiz history over time with a per-category breakdown.

Sign recognition questions in both Study and Quiz show the actual sign image rather than a text description, matching how the SGI knowledge test presents them.

## Content

All content is sourced from the official SGI Driver's Handbook. Categories include:

- Speed Limits
- Right of Way
- Traffic Signs & Signals
- Road Sign Meanings (all 74 signs, image-based)
- Turning & Lane Changes
- Parking Rules
- Following Distance & Space Management
- Impaired & Distracted Driving
- Highway Driving
- Emergency Vehicles
- School & Playground Zones
- Night Driving & Weather
- Saskatoon-Specific Rules
- Road Sharing

## Tech stack

- **SwiftUI** — all UI
- **SwiftData** — persistence for categories, flashcard progress, and quiz history
- **Swift Charts** — progress chart on the Progress tab
- **SF Symbols** — iconography throughout

Requires iOS 17+.

## Getting started

1. Clone the repo
2. Open `Drivah.xcodeproj` in Xcode
3. Select a simulator or connected device and press ⌘R

No dependencies to install — no Swift packages are used.
