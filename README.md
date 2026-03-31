# Flutter E-Commerce App

A scalable Product Catalog and Cart system built using Flutter.
This project focuses on clean architecture, offline-first design, and efficient state management.

---

## Overview

The application enables users to browse products, perform search and filtering, and manage a persistent cart. The implementation emphasizes maintainability, performance, and clear separation of concerns.

---

## Features

* Product listing with infinite scroll (local pagination)
* Debounced search for optimized performance
* Filtering by category and price range
* Optimistic cart updates (instant UI response)
* Persistent cart using Hive (data survives app restart)
* Offline support with cached data fallback
* Cached images using CachedNetworkImage
* Shimmer loading states
* Error handling with retry mechanism

---

## Architecture

The project follows a clean architecture approach:

```
UI (Views)
   ↓
State Management
   ↓
Repository
   ↓
Data Sources (Remote API + Local Hive)
```

### Key Principles

* Clear separation of concerns
* No API calls inside UI
* Repository manages data from both API and local storage
* State management handles UI updates and business logic

---

## State Management

This project uses Provider for state management.

* State is managed using ChangeNotifier
* UI updates are triggered using notifyListeners()
* Dependency injection is handled using MultiProvider
* Debounced search is implemented manually using Timer

The implementation ensures predictable state updates and maintains a clean data flow across the application.

---

## Tech Stack

* Flutter
* Provider (State Management)
* Dio (Networking with Interceptors)
* Hive (Local Storage and Caching)
* CachedNetworkImage
* Connectivity Plus
* Shimmer

---

## Offline Strategy

* On application startup:

  * Cached data is loaded from Hive and displayed immediately
  * API call is triggered if network is available
  * Cache is updated in the background

* When offline:

  * Cached data is displayed
  * Application continues functioning without interruption

---

## Cart Logic

* Centralized cart state using Provider
* Supports:

  * Add and remove items
  * Increment and decrement quantity
  * Total price calculation
* Cart data is persisted using Hive

---

## Search Optimization

* Debounced search implemented using Timer
* Prevents unnecessary processing during user input

---

## Project Structure

```
lib/
├── core/
│   └── network/
├── data/
│   ├── models/
│   ├── sources/
│   │   ├── remote/
│   │   └── local/
│   └── repositories/
├── presentation/
│   ├── providers/
│   ├── views/
│   └── widgets/
├── main.dart
```

---

## Testing

Unit tests included for:

* Cart total calculation
* Item increment and decrement logic

---

## How to Run

1. Clone the repository
2. Run:

   ```
   flutter pub get
   ```
3. Run the app:

   ```
   flutter run
   ```

---

## APK Download

[https://drive.google.com/file/d/1HPaTXnRIZ8ogy8e4A7-DBQDsqs1zmvbf/view?usp=sharing]

---

## Demo Video

[https://drive.google.com/file/d/1z8Z57t3i6JQbbNKxSAL7K6vVMFlhkpQd/view?usp=drive_link]

---

## GitHub Repository

[https://github.com/jithinbju/reciprocal-solutions]

---

## Author

Jithin B

---

## Notes

The project prioritizes architectural clarity, offline capability, and reliable state management over UI complexity.
