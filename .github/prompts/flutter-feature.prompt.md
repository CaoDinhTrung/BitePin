---
agent: agent
description: Scaffold a complete Flutter DDD feature (Domain, Infrastructure, Application, Presentation) without tests or setState.
---

# Scaffold the Flutter feature requested by the user strictly following `.github/instructions/flutter-ddd.instructions.md`

1. **Domain:** Entity, ValueObjects (if needed), and `I<Feature>Repository` returning `FutureResult<T>`.
2. **Infrastructure:** DTO with `toDomain()`, Retrofit `ApiService` interface, RemoteDataSource, and `RepositoryImpl` using `RemoteHandlerMixin`.
3. **Application:** UseCases and Cubit/Bloc registered with `injectable`.
4. **Presentation:** Responsive Page + `const` Widgets using `BlocBuilder`/`ValueNotifier` (NO `setState`).
Do NOT generate test files.
