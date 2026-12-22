# Kapok

<p align="center">
   <br />
  <img
    width="200"
    height="200"
    alt="kapok_icon"
    src="https://github.com/user-attachments/assets/e744cb33-858e-4d11-b096-c7836504bee8"
  />
   <br />
   <br />
</p>

<p align="center">
  <a href="https://github.com/ShreyanshMisra/Kapok/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/ShreyanshMisra/Kapok/actions/workflows/ci.yml/badge.svg?branch=main"></a>
  <img alt="Flutter 3.35.4" src="https://img.shields.io/badge/Flutter-3.35.4-02569B?logo=flutter">
  <img alt="iOS and Android" src="https://img.shields.io/badge/platform-iOS%20%7C%20Android-lightgrey">
</p>

**Kapok** is a mobile application for coordinating volunteer disaster response teams. Built with Flutter and Firebase, it enables organizations to efficiently manage tasks, teams, and field operations during crisis response, even in areas with limited connectivity.

Developed for the **A Fair Resolution, LLC**, led by **Dr. Leah Wing**, Professor of Legal Studies. The application will be handed off to the RN Response Network (RNRN), a national network of direct-care RNs powered by National Nurses United, that coordinates sending volunteers to disaster stricken areas where and when they are needed most.

<p align="center">
  <img src="docs/images/map.png" width="23%" alt="Map with task pins and priority stars">
  <img src="docs/images/tasks.png" width="23%" alt="Task list grouped by status">
  <img src="docs/images/team.png" width="23%" alt="Team page with invite code and members">
  <img src="docs/images/tasks-dark-es.png" width="23%" alt="Task list in Spanish and dark mode">
</p>
<p align="center"><sub>Web build with sample data</sub></p>

## At a Glance

| | |
|---|---|
| **For** | Volunteer nurses of the RN Response Network, a program of National Nurses United |
| **Owner** | A Fair Resolution, LLC |
| **Problem** | Coordinating people and tasks in a disaster area with little or no signal |
| **Platforms** | iPhone (iOS 15+), then Android (7.0+) |
| **Status** | Preparing the first App Store release: [what's left](./docs/15_store_readiness_evaluation.md) |

---

## Features

- **Team Management**: create teams, share join codes, manage membership, transfer leadership
- **Task Coordination**: create, assign, and track location-based tasks with priorities (★–★★★) and categories
- **Interactive Maps**: Mapbox-powered maps with task pins, address search, and offline caching
- **Offline-First**: works without internet; queued changes sync automatically when connected
- **Multi-Language**: English and Spanish
- **Role-Based Access**: Team Member, Team Leader, and Admin roles
- **Privacy**: in-app account deletion; works without location permission

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter (Dart) |
| Backend | Firebase (Auth, Firestore, Crashlytics, Analytics) |
| Maps | Mapbox Maps SDK (mobile), Mapbox GL JS (web) |
| Local Storage | Hive |
| State Management | BLoC Pattern |

---

## How It Works

```mermaid
flowchart LR
    UI["Pages and widgets"] <--> Bloc["BLoCs"]
    Bloc <--> Repo["Repositories"]
    Repo --> Sync["SyncService"]
    Repo <--> Cache[("Hive on the device")]
    Repo <--> Fire[("Firestore")]
    Sync -->|online| Fire
    Sync -->|offline| Cache
    Repo --> Map[("Mapbox offline maps")]
```

### Key Engineering Decisions

- **[Invite codes are checked by the security rules](./docs/adr/001-invite-code-proof.md)**, so joining a team is safe without any server code.
- **[Offline changes are queued with their author](./docs/adr/002-offline-write-queue.md)** and replayed in order. Refused changes are shown, never dropped.
- **[Mapbox stores the offline maps](./docs/adr/003-mapbox-offline-maps.md)**, in the same place the map reads from.
- **[Deleting an account keeps the team's tasks](./docs/adr/004-account-deletion.md)** without the person's name.

The Firestore rules have their own [test suite](./firebase/rules_test.py), which CI runs against the emulator. More in [Architecture](./docs/03_architecture.md).

---

## Project Structure

```
Kapok/
├── app/          # Flutter application source code
├── firebase/     # Security rules, their tests, and indexes
├── docs/         # Technical, handoff, store, and user documentation
├── .github/      # CI: format, analyze, tests, rules tests
└── CHANGELOG.md
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.35.4 (stable; Dart ^3.9.2)
- [Firebase CLI](https://firebase.google.com/docs/cli) (for rules deploys)
- Mapbox public access token (`pk.*`)
- Xcode 26+ for iOS, Android Studio / SDK for Android

### Setup

1. Clone the repository
   ```bash
   git clone https://github.com/ShreyanshMisra/Kapok.git
   cd Kapok/app
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Configure environment variables
   ```bash
   cp .env.example .env   # then set MAPBOX_ACCESS_TOKEN=pk....
   ```

4. Add the Firebase config files (gitignored; download from the `build-kapok` Firebase project). See [`app/README.md`](./app/README.md).

5. Run the application
   ```bash
   flutter run
   ```

`flutter run` connects to the production database. To try the app with sample data instead, skip step 4 and add `-t tool/demo_main.dart`.

### Running on Specific Platforms

```bash
flutter run -d ios         # iOS Simulator (iPhone only)
flutter run -d android     # Android Emulator
flutter run -d chrome      # Web (development/QA only)
```

See [CONTRIBUTING](./CONTRIBUTING.md) for the development workflow.

---

## Documentation

Comprehensive documentation is available in the [`/docs`](./docs) folder. If you're taking over the project, start with the [handoff quickstart](./HANDOFF_QUICKSTART.md).

| Doc | Contents |
|-----|----------|
| [01 Overview](./docs/01_overview.md) | Purpose, features, roles, platforms |
| [02 Tech Stack](./docs/02_tech_stack.md) | Dependencies and platform configuration |
| [03 Architecture](./docs/03_architecture.md) | Layers, BLoCs, routes, data flow |
| [04 Authentication](./docs/04_features_authentication.md) | Sign-in/up, password reset, account deletion |
| [05 Tasks](./docs/05_features_tasks.md) | Task model, pages, permissions |
| [06 Teams](./docs/06_features_teams.md) | Teams, join codes, leadership, close vs. delete |
| [07 Map](./docs/07_features_map.md) | Map page, offline regions, web/mobile controllers |
| [08 Profile & Settings](./docs/08_features_profile.md) | Profile, Settings, legal docs, About |
| [09 Data Models](./docs/09_data_models.md) | Models, enums, Firestore collections |
| [10 Services](./docs/10_services.md) | Services, data sources, repositories |
| [11 Project Structure](./docs/11_project_structure.md) | Directory layout and config files |
| [12 Development Notes](./docs/12_development_notes.md) | Setup, building, rules deploys, client decisions |
| [13 Handoff](./docs/13_handoff_documentation.md) | Store publishing steps |
| [14 User Manual](./docs/14_user_manual.md) | End-user guide |
| [15 Store Readiness](./docs/15_store_readiness_evaluation.md) | Current release status and what's left |
| [16 Client Submission Guide](./docs/16_client_store_submission_guide.md) | Business-owner actions for publishing |
| [ADRs](./docs/adr/README.md) | Why the main technical choices were made |

---

## Development Team

Kapok was developed by [**BUILD UMass**](https://buildumass.com/), a student-led software development organization at the University of Massachusetts Amherst.

### Fall 2025

| Role | Name |
|------|------|
| Project Lead | Shreyansh Misra |
| Product Manager | Shriya Sanas |
| Software Developers | Sonny Zhang, Brian Nguyen, Kiran Balasundaram Kuppuraj, Dia Sutaria, Ngoc Duc Nghiem, Shivansh Soni, Jonathan Zhang |

### Spring 2025

| Role | Name |
|------|------|
| Project Leads | Shreyansh Misra, Adhiraj Chadha |
| Product Manager | Aastha Agrawal |
| Software Developers | Shobhit Mehrotra, Ahmed Khan, Chau Tran, Atonbara Diete-Koki, Abhignan Muppavaram |

### Fall 2024

| Role | Name |
|------|------|
| Project Leads | Shreyansh Misra, Adhiraj Chadha |
| Product Managers | Arushi Agrawal, Aastha Agrawal |
| Software Developers | Emmet Hamell, Ahmed Khan, Shobhit Mehrotra, Suryam Gupta, Abhignan Muppavaram, Atonbara Diete-Koki |

### Spring 2024

| Role | Name |
|------|------|
| Project Lead | Eric Wu |
| Product Managers | Shreyansh Misra, Khushi Rajoria |
| Software Developers | Emmet Hamell, Shobhit Mehrotra, Suryam Gupta, Adhiraj Chadha, Kevin Li |

---

## Acknowledgments

- **Dr. Leah Wing** — National Center for Technology and Dispute Resolution, UMass Amherst
- **A Fair Resolution, LLC** — Application handoff partner
- **National Nurses United** — End-user organization
- **BUILD UMass** — Student development team

---

## License

This project is proprietary software developed for A Fair Resolution, LLC. All rights reserved.
