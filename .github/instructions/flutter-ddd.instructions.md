---
applyTo: "mobile/**/*.dart"
---

# Flutter DDD & Performance Skill (BitePin)

## 1. Strict 4-Layer DDD Structure (Under `mobile/lib/`)

- `application/`
  - `core/`: Base `UseCase<Type, Params>`, `NoParams`, common Bloc/Cubit mixins.
  - `use_cases/`: Single-responsibility business actions returning `FutureResult<T>`.
  - `blocs/` & `cubits/`: State management classes annotated with `@injectable`.
- `domain/`
  - `core/`: `typedef FutureResult<T> = Future<Either<Failure, T>>`, sealed `Failure` classes, `ValueObject<T>`.
  - `entities/`: Pure immutable Dart classes (NO JSON annotations or `fromJson`/`toJson`).
  - `i_repositories/`: Abstract repository contracts returning `FutureResult<T>`.
  - `value_objects/`: Validated domain types (`PhoneNumber`, `Coordinates`, `SearchRadius`).
- `infrastructure/`
  - `core/`: `AppException`, `BaseResponse<T>`, `PaginatedResponse<T>`, `RemoteHandlerMixin` (`handleApi`, `handleRemote`, `handleLocal`).
  - `dtos/`: JSON serializable models with `toDomain()` mapper.
  - `repositories_impl/`: Concrete implementations using `with RemoteHandlerMixin` and `@LazySingleton(as: IRepository)`.
  - `data_sources/remote/` & `local/`: Data source abstractions & implementations.
  - `services/`: Abstract Retrofit `@RestApi()` interfaces.
- `presentation/`
  - `core/`: `BitePinTheme` (Light/Dark), responsive Mobile/Tablet helpers, `Failure` -> UI message mapper.
  - `widgets/`: Reusable, `const`-optimized stateless widgets.
  - `pages/`: Screen widgets wiring `BlocProvider` and `ValueNotifier`.

## 2. Core Reusability Rules

- NEVER duplicate `try/catch` or `DioException` handling in repositories. Always wrap calls with `RemoteHandlerMixin.handleRemote()` or `handleApi()`.
- ALWAYS use `FutureResult<T>` instead of `Future<Either<Failure, T>>`.
- Centralize API response unwrapping inside `BaseResponse<T>`.

## 3. State Management, DI & Performance

- Use `get_it` + `injectable` for ALL dependencies. Never instantiate services/repos inside widgets.
- **FORBIDDEN: `setState()`**. Use `ValueNotifier` + `ValueListenableBuilder` for local UI state (tabs, toggles, radius chips, form inputs) and `Bloc`/`Cubit` (`buildWhen`, `BlocSelector`) for feature state.
- Always use `const` constructors, dispose all `ValueNotifier`/`TextEditingController`, and extract large UI blocks into `StatelessWidget` classes instead of `_buildX()` methods.
- **NO TEST FILES:** Never generate `*_test.dart` files unless explicitly asked.
