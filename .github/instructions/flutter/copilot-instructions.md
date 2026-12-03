---
applyTo: "**/*.dart"
---
# BITEPIN FLUTTER ARCHITECTURE & CODING STANDARDS

Follow `AGENTS.md` strictly. Every Dart file generated MUST obey these rules:

## 1. STATE MANAGEMENT & REBUILD OPTIMIZATION

- **ZERO `setState`:** NEVER use `setState(...)` anywhere in the codebase.
- Use `ValueNotifier` + `ValueListenableBuilder` for local UI state (switches, tabs, form toggles, bottom sheets).
- Extract static or isolated UI blocks into private `StatelessWidget` classes (`_WidgetName`).
- Use `Bloc` for event-driven, debounced, or multi-step flows (e.g., Auth, Mapbox viewport search, Discovery feed pagination). Use `Cubit` for straightforward state transitions (e.g., toggling Store status, Profile loading).

## 2. STRICT 4-LAYER DDD STRUCTURE (`lib/`)

1. `lib/application/`
   - `core/`: Shared application base classes, Bloc observers, debounce transformers.
   - `blocs/`: Feature `Bloc` classes (`*_bloc.dart`, `*_event.dart`, `*_state.dart`).
   - `cubits/`: Feature `Cubit` classes (`*_cubit.dart`, `*_state.dart`).
2. `lib/domain/`
   - `core/`: Domain base utilities, `failures/` (`Failure` subclasses), and `exceptions/` (custom API/cache exceptions).
   - `entities/`: Pure domain models. **NAMING RULE:** File name MUST end with `_entity.dart` (e.g., `store_entity.dart`), while the Dart class name MUST NOT contain the word `Entity` (e.g., `class Store`, `class User`).
   - `value_objects/`: Encapsulated field validation objects (e.g., `EmailAddress`, `Password`, `StoreName`, `StoreQuota`, `GeoPoint`).
   - `abs_repositories/`: Abstract interfaces named `I{Feature}Repository` with bodyless methods returning `Future<Either<Failure, T>>`.
3. `lib/infrastructure/`
   - `core/`: Shared infra utilities + `di/` (`GetIt` & `Injectable` setup registering `Dio`, `FlutterSecureStorage`, `PrettyDioLogger`, `RefreshTokenInterceptor`).
   - `data_sources/remote/`: `I{Feature}RemoteDataSource` + `{Feature}RemoteDataSourceImpl`.
   - `data_sources/local/`: `I{Feature}LocalDataSource` + `{Feature}LocalDataSourceImpl` (caches tokens, expiry timestamps, user role, basic profile).
   - `services/`: `{Feature}ApiService` using `Retrofit` annotations.
   - `repositories_impl/`: `{Feature}RepositoryImpl implements I{Feature}Repository` mapping exceptions to `Left(Failure)` and DTOs to `Right(DomainClass)`.
   - `dtos/`: `{Feature}Dto` with `fromJson`/`toJson` and `toDomain()` mapper.
4. `lib/presentation/`
   - `core/`: `colors/`, `theme/` (light & dark mode), `snackbar/` (success/failure/warning), `textsizes/`, `textstyles/`, `radius/`, `widgets/` (`AppTextFormField`, `AnimatedPillSwitch`, `AppButton`).
   - `pages/`: Feature-grouped folders (e.g., `pages/auth/login_page.dart`, `pages/auth/register_page.dart`, `pages/auth/verify_email_page.dart`).

## 3. MAPBOX & ENV

- Use official `mapbox_maps_flutter` for Mapbox rendering and custom markers.
- Load `API_BASE_URL` and `MAPBOX_PUBLIC_TOKEN` via `.env` (with `.env.example` mirrored).
