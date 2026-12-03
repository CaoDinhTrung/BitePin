---
name: bitepin-ddd-module
description: Scaffolds or implements a single BitePin Flutter feature across Domain, Infrastructure, Application, and Presentation layers following strict DDD and zero-setState rules.
---
# Workflow for Implementing a Single Flutter Feature

1. **Verify Scope:** Confirm only ONE module is targeted and check if major changes require user approval.
2. **Domain First:** Create `value_objects/`, pure class in `entities/*_entity.dart` (no `Entity` suffix in class name), and `abs_repositories/i_*_repository.dart` returning `Either<Failure, T>`.
3. **Infrastructure Second:** Create `dtos/*_dto.dart` with `toDomain()`, `services/*_api_service.dart` (Retrofit), `data_sources/remote/` & `local/`, and `repositories_impl/*_repository_impl.dart`. Register in `infrastructure/core/di/`.
4. **Application Third:** Implement `Bloc` or `Cubit` in `application/blocs/` or `application/cubits/`.
5. **Presentation Last:** Build UI in `presentation/pages/<feature>/` using `presentation/core/` widgets, `BlocBuilder`/`BlocListener`, and `ValueNotifier`. Never call `setState`.
6. **Self-Audit:** Scan generated files to ensure 0 occurrences of `setState`, 0 `*Entity` class names, and 0 test files.
