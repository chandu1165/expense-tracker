# Expense Tracker App

A modern Flutter and Dart expense tracker for managing daily spending, income, budgets, wallet accounts, reports, and local smart insights. The app is dark-first, offline-ready, and built as a polished finance dashboard for web, Android, and Windows.

## Current Status

This project is a working Flutter MVP with local persistence and production web build support. Firebase, real biometrics, and cloud sync are planned next-phase integrations.

## Features

- Dark-first splash screen with app logo, name, loading animation, and tagline
- Home dashboard with total balance, monthly budget progress, income, expenses, savings, smart suggestion, analytics, and recent transactions
- Add, edit, delete, swipe-delete, and view transaction details
- Expense and income tracking with title, amount, category, date, notes, and payment method
- Predefined categories with icons, colors, and monthly totals
- Statistics screen with monthly trend chart, category breakdown, search, filters, and sorting
- Budget planning with monthly and category-wise limits plus exceeded alerts
- Wallet account overview for Cash, Bank, UPI, Debit Card, and Credit Card
- Profile settings for dark mode and INR, USD, EUR currency switching
- PIN protection with lock and unlock flow
- Bill reminders with add, complete, and delete actions
- PDF report export
- CSV transaction export for spreadsheet use
- Local AI-style insights based on current transactions and budget usage
- Voice-style quick entry by typing phrases like `food 250 lunch`
- Receipt text scanner that extracts an amount from pasted bill text
- JSON backup download and clipboard copy
- Offline local storage using `shared_preferences`
- Responsive layouts for phones, tablets, desktop, and web

## Tech Stack

- Flutter
- Dart
- Provider
- fl_chart
- shared_preferences
- intl
- pdf
- uuid

## Folder Structure

```text
lib/
  models/
  providers/
  screens/
  services/
  themes/
  utils/
  widgets/
  main.dart
```

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Run on a connected device or emulator:

```bash
flutter run
```

Run in a web server:

```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8080
```

Build for web:

```bash
flutter build web
```

## Quality Checks

```bash
flutter analyze
flutter test
flutter build web
```

## Development Roadmap

### Phase 1: Completed

- Flutter project setup
- Dark-first UI
- Bottom navigation
- Dashboard
- CRUD transactions
- Budgets
- Statistics
- Local storage
- Profile tools
- PDF and CSV export
- PIN lock
- Local reminders

### Phase 2: Recommended Next

- Firebase Authentication
- Google Sign-In
- Firestore cloud sync
- Real biometric authentication
- Push/local notifications
- Native OCR receipt scanning
- Real speech-to-text voice input
- Savings goal tracker
- App icon and splash asset generation

## Notes

Some advanced features are implemented locally as MVP workflows. For example, AI insights are rule-based local analysis, voice entry is text-based quick entry, and receipt scanning accepts pasted receipt text. These can be upgraded with cloud AI, speech-to-text, and OCR packages later.
