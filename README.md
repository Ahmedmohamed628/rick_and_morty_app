# Rick and Morty App

A production-ready Flutter app focusing on clean architecture, dynamic pagination, and robust
offline caching using the Rick and Morty API.

---

## Demo & UI

| Light Mode                                      | Dark Mode                                      | Features in Action (Scroll & Search)           |
|-------------------------------------------------|------------------------------------------------|------------------------------------------------|
| <img src="assets/readme/light.png" width="250"> | <img src="assets/readme/dark.png" width="250"> | <img src="assets/readme/demo.gif" width="250"> |

---

## Architecture & Project Structure

The project strictly follows a **Feature-First Clean Architecture** with a clear separation of
concerns split into `core` and `features`:

### Repository Structure

```text
lib/
├── core/
│   ├── constants/       # app_colors, routes, strings
│   ├── errors/          # failure handling
│   ├── network/         # dio_client, api_service, error_handler, api_constants
│   └── theme/           # app_theme + theme_cubit (dynamic mode)
├── features/
│   └── character_home_screen/
│       ├── data/        # model, repository, api_service_modified
│       ├── logic/       # character_cubit, 
│       └── ui/          # screens (home & details), widgets
├── app_routers.dart     # Centralized routing configuration
└── main.dart            # App entry point
```

### Layer Responsibilities

* **Core Layer:** Houses the app's global setup—`Dio` client for network calls, shared error
  handlers, app constants, and `ThemeCubit` for managing light/dark mode.
* **Data Layer:** Handles raw data fetching and maps API responses into clean Dart models via
  repositories.
* **Logic Layer (Cubit):** Manages UI states through the main `character_cubit` which handles data
  fetching, pagination, and search filtering.
* **UI Layer:** Pure presentation layer split into full `screens` (Home & Details) and reusable
  components/`widgets`.

---

### Core Logic & Highlights

* **Infinite Scroll (Pagination):** Triggers automatically when the user scrolls past 80% of the
  screen. It pre-fetches the next page smoothly and includes safety checks to block duplicate API
  calls while loading.
* **Debounced Search:** Added a `350ms` delay on the search bar. It delays the API request until the
  user stops typing, saving heavy server resources.
* **Memory & State Optimization:**
  * Uses `List.from()` inside `emit()` to update the memory reference pointer, forcing the UI to
    always rebuild correctly on state changes.
  * Disposes and cancels all `ScrollControllers`, `Timers`, and `StreamSubscriptions` properly to
    eliminate memory leaks.
* **Smart Network Retry:** Uses `connectivity_plus` to listen to live internet changes. If a request
  fails due to network loss, the app pauses scrolling and **instantly retries** fetching the failed
  page the exact millisecond the device goes back online.

