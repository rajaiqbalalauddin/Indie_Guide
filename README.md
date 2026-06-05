# IndieGuide — The Indie Game Dev Expert System

A rule-based expert system that guides beginner and intermediate indie game developers through key game development decisions. Built as a Flutter mobile app for the **WID2001 Knowledge Representation and Reasoning** course (Semester 2, 2025/2026).

## Overview

IndieGuide helps self-taught developers avoid common pitfalls — like choosing the wrong engine, setting unrealistic goals, or neglecting performance constraints — by matching their scenario (skill level, platform, team size, project scope) against expert rules using forward and backward chaining inference.

**No LLM involved.** The system uses a custom Dart inference engine with rules encoded in a JSON knowledge base, derived from structured interviews with domain expert Madam Mas Idayu Md Sabri.

**SDG Alignment:** SDG 4 — Quality Education (Target 4.4)

## Project Structure

```
├── indie_guide/              # Flutter/Dart mobile app (production)
│   ├── lib/
│   │   ├── data/             # Data layer (knowledge service)
│   │   ├── domain/           # Domain models & inference engine
│   │   └── ui/               # UI layer (views, view models, theme)
│   ├── assets/
│   │   └── knowledge_base.json
│   └── test/                 # Widget & inference engine tests
├── Phone app layout design/  # UI/UX design prototype (Vite + TypeScript + Shadcn)
└── Indie Guide ES Knowledge.md  # Knowledge documentation & expert rules
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (>= 3.7.0)
- Dart SDK (bundled with Flutter)

### Run the App

```bash
cd indie_guide
flutter pub get
flutter run
```

### Run Tests

```bash
cd indie_guide
flutter test
```

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Provider
- **Navigation:** go_router
- **Typography:** Google Fonts
- **Knowledge Base:** JSON with custom rule matcher
- **Inference:** Forward + backward chaining (no LLM)

## Team — OCC 1 Group 20 "Learn and Hustle"

| Name | Matrix | Role |
| --- | --- | --- |
| Kearney Leith Julius | 23001894 | Project Manager |
| Adam bin Azuddin | 23002641 | Programmer |
| Ameer Zafran bin Mohd Abdullah Shabri | 23002223 | Domain Expert |
| Nabil Irfan bin Muhamad Sakowi | 23001886 | Knowledge Engineer |
| Raja Iqbal Alauddin Bin Raja Khalid | 23002299 | End User |
