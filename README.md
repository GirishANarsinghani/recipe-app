# Recipe App

A Flutter recipe browsing app built with Clean Architecture, BLoC, Dio and Hive, backed by [DummyJSON](https://dummyjson.com)'s auth and recipes APIs.

## Features

- Username/password login, persistent session, auto-login on restart, logout
- Automatic access-token refresh with request retry, and force-logout when refresh fails
- Recipe list with search, cuisine filter, sort, pull-to-refresh, skeleton loaders
- Recipe detail screen (ingredients, instructions, time, calories, servings)
- Offline-first caching: instant load from cache, silent background sync
- Centralized logging of all API requests/responses/errors

## Architecture

Feature-based Clean Architecture, three layers per feature:

```
lib/
├── core/
│   ├── constants/     # API + storage keys
│   ├── error/         # exceptions (data layer) -> failures (domain/UI layer)
│   ├── network/       # DioClient + interceptors, connectivity check
│   ├── storage/       # SecureStorageService (tokens), HiveService (recipe cache)
│   ├── utils/         # Result<T> (Either-like), AppLogger
│   └── di/            # get_it service locator
├── features/
│   ├── auth/
│   │   ├── data/          # UserModel, AuthRemoteDataSource, AuthRepositoryImpl
│   │   ├── domain/         # User entity, AuthRepository contract, use cases
│   │   └── presentation/   # AuthBloc, Login/Splash pages
│   └── recipes/
│       ├── data/           # RecipeModel, remote + local (Hive) data sources, RecipeRepositoryImpl
│       ├── domain/          # Recipe entity, RecipeRepository contract, use cases
│       └── presentation/    # RecipeListBloc, RecipeDetailCubit, pages, widgets
├── app.dart
└── main.dart
```

Dependency rule: `presentation -> domain <- data`. Domain defines repository interfaces and entities with zero Flutter/Dio/Hive imports; data implements those interfaces; presentation only talks to domain (via use cases) and never imports Dio/Hive/DioException directly. No API calls happen inside widgets — every widget reads from a Bloc/Cubit.

## State management — flutter_bloc

- **AuthBloc**: `AuthCheckRequested` (splash bootstrap), `AuthLoginRequested`, `AuthLogoutRequested`, `AuthSessionExpired` (fired internally when refresh fails). States: `AuthInitial → AuthLoading → AuthAuthenticated | AuthUnauthenticated | AuthError`.
- **RecipeListBloc**: loads cached recipes first, then fetches from network; also handles search/filter/sort as pure state transforms over the already-loaded list (no re-fetch needed). States: `RecipeListLoading | RecipeListLoaded(allRecipes, query, cuisineFilter, sort, isFromCache, isRefreshing) | RecipeListError`. Empty state is a derived UI case (`displayedRecipes.isEmpty`) rather than a separate bloc state, since it's just a rendering of a valid Loaded state with zero matches.
- **RecipeDetailCubit**: single-purpose `fetchRecipe(id)` → `RecipeDetailLoading | RecipeDetailLoaded | RecipeDetailError`.

All blocs are provided via `get_it` (`sl<T>()`) and constructed with `BlocProvider(create: ...)` scoped to the page that needs them (list/detail), except `AuthBloc` which is app-scoped.

## Networking layer (Dio)

`DioClient` (`lib/core/network/dio_client.dart`) builds a single `Dio` instance with base URL/timeouts and four interceptors, registered in a deliberate order (Dio runs `onRequest` in add-order, but `onError`/`onResponse` in *reverse* add-order):

1. **AuthInterceptor** — attaches `Authorization: Bearer <token>` to every request except `/auth/login` and `/auth/refresh`.
2. **AppLoggingInterceptor** — logs every request, response and error via `AppLogger` (wraps the `logger` package).
3. **ErrorInterceptor** — maps raw `DioException`s into typed exceptions (`NetworkException`, `UnauthorizedException`, `InvalidCredentialsException`, `ServerException`) so the data layer never inspects Dio internals.
4. **TokenRefreshInterceptor** — added last, so it gets first crack at `onError` (reverse order). See below.

## Token refresh strategy

On any `401`:

1. `TokenRefreshInterceptor` checks it isn't already a retry and isn't the refresh call itself.
2. It calls `POST /auth/refresh` with the stored refresh token, using a **separate** bare `Dio` instance (no interceptors) to avoid recursive 401 handling.
3. Concurrent 401s are coalesced through a single `Completer<bool>` — only one refresh request is ever in flight; other failed requests await the same result.
4. On success: new tokens are saved to secure storage, the original request is replayed once (`extra['retried'] = true` prevents infinite retry loops) via `handler.resolve`.
5. On failure: secure storage is cleared and `SessionExpiredNotifier` (a broadcast stream) fires. `AuthBloc` subscribes to this stream and force-logs-out from anywhere in the app, regardless of which screen triggered the failed request.

Tokens (`access_token`, `refresh_token`) and the last-known user JSON live in `flutter_secure_storage` — never in `SharedPreferences` or plain files, and never hardcoded.

## Offline caching strategy

Recipes are cached with **HiveCE** (`lib/core/storage/hive_service.dart`) as a single JSON-encoded blob in a `Box<String>`, keyed by cache key + cached-at timestamp — avoids generated type adapters entirely while keeping the exact API response shape.

Flow (`RecipeListBloc._onStarted`):
1. Read `getCachedRecipesUseCase()` — if non-empty, emit `RecipeListLoaded(isFromCache: true, isRefreshing: true)` immediately (instant paint, no spinner-only screen on repeat launches).
2. In parallel, call `fetchRecipesUseCase()` (checks connectivity via `connectivity_plus` first).
   - No internet or a network error → keep showing cached data, just stop the refresh indicator (silent failure). If there was no cache either, surface `RecipeListError`.
   - Success → cache the fresh list to Hive and emit `RecipeListLoaded(isFromCache: false)`.
3. Pull-to-refresh dispatches `RecipeListRefreshed`, which re-runs step 2 only.

Recipe detail also falls back to the cached list entry (`RecipeRepositoryImpl.getRecipeById`) when offline or when the single-recipe network call fails, so tapping into a recipe you've already seen in the list works offline too.

## Error handling & UX

Every failure surfaced to the UI is a `Failure` (`core/error/failures.dart`) with a friendly message — raw `DioException`/`Exception` objects never reach a widget. Covered cases: no internet, invalid login, token expiry (silent refresh or forced logout), server errors, and empty recipe results (rendered as an empty-state view, not an error).

## Running

```bash
flutter pub get
flutter run
```

Demo login credentials (DummyJSON test users): `emilys` / `emilyspass`.

## Notable packages

| Purpose | Package |
|---|---|
| State management | flutter_bloc |
| Networking | dio |
| Secure token storage | flutter_secure_storage |
| Offline cache | hive_ce / hive_ce_flutter |
| DI | get_it |
| Connectivity check | connectivity_plus |
| Logging | logger |
| Images | cached_network_image |
| Skeleton loaders | shimmer |
