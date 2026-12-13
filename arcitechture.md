# Flutter Pure Clean Architecture
## Complete Development Guide & Project Standards

**Architecture:** Feature-First Clean Architecture  
**State Management:** BLoC / Cubit  
**Dependency Injection:** GetIt  
**Networking:** Dio  
**Error Handling:** Either / Failure Pattern  
**Testing:** flutter_test / bloc_test / mocktail

---

# 1. Introduction

This project follows Pure Clean Architecture with Feature-First organization and BLoC state management.

The primary goal is to build a scalable, maintainable, testable, and reusable Flutter application.

The architecture strictly separates:

1. Presentation Layer
2. Domain Layer
3. Data Layer
4. Core Infrastructure
5. Application Configuration

Every feature must maintain its own responsibilities and should not depend on the internal implementation of another feature.

## Architecture Principles

- SOLID principles.
- Separation of concerns.
- Dependency Inversion Principle.
- Single Responsibility Principle.
- Repository Pattern.
- Use Case Pattern.
- Dependency Injection.
- Unidirectional data flow.
- Feature-based modular organization.
- Test-driven and testable development.

---

# 2. Complete Project Folder Structure

The following structure is the recommended standard for the entire project.

```text
lib/
│
├── main.dart
│
├── app/
│   ├── app.dart
│   │
│   ├── bootstrap/
│   │   └── app_bootstrap.dart
│   │
│   ├── config/
│   │   ├── app_config.dart
│   │   └── environment.dart
│   │
│   ├── di/
│   │   └── injection_container.dart
│   │
│   ├── router/
│   │   ├── app_router.dart
│   │   ├── route_names.dart
│   │   └── route_guards.dart
│   │
│   └── theme/
│       ├── app_theme.dart
│       ├── app_colors.dart
│       ├── app_text_styles.dart
│       └── app_dimensions.dart
│
├── core/
│   │
│   ├── constants/
│   │   ├── app_constants.dart
│   │   └── storage_keys.dart
│   │
│   ├── error/
│   │   ├── exceptions.dart
│   │   ├── failures.dart
│   │   └── error_mapper.dart
│   │
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── network_info.dart
│   │   ├── network_interceptor.dart
│   │   └── api_endpoints.dart
│   │
│   ├── storage/
│   │   ├── local_storage.dart
│   │   └── secure_storage.dart
│   │
│   ├── usecase/
│   │   └── usecase.dart
│   │
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── date_utils.dart
│   │   └── logger.dart
│   │
│   ├── extensions/
│   │   ├── context_extensions.dart
│   │   └── string_extensions.dart
│   │
│   ├── services/
│   │   └── notification_service.dart
│   │
│   └── shared/
│       ├── widgets/
│       ├── enums/
│       └── models/
│
├── features/
│   │
│   ├── auth/
│   │   │
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user_entity.dart
│   │   │   │
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart
│   │   │   │
│   │   │   └── usecases/
│   │   │       ├── login_usecase.dart
│   │   │       ├── register_usecase.dart
│   │   │       ├── logout_usecase.dart
│   │   │       └── get_current_user_usecase.dart
│   │   │
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_remote_datasource.dart
│   │   │   │   └── auth_local_datasource.dart
│   │   │   │
│   │   │   ├── models/
│   │   │   │   └── user_model.dart
│   │   │   │
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   │
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── login/
│   │       │   │   ├── login_bloc.dart
│   │       │   │   ├── login_event.dart
│   │       │   │   └── login_state.dart
│   │       │   │
│   │       │   └── register/
│   │       │       ├── register_bloc.dart
│   │       │       ├── register_event.dart
│   │       │       └── register_state.dart
│   │       │
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   └── register_page.dart
│   │       │
│   │       └── widgets/
│   │           ├── auth_text_field.dart
│   │           └── auth_button.dart
│   │
│   ├── home/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   │
│   ├── profile/
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   │
│   └── settings/
│       ├── domain/
│       ├── data/
│       └── presentation/
│
└── generated/
    └── generated files only
```

Each feature owns its complete business functionality.

Do not create global folders for all BLoCs, all repositories, or all models. Keep feature-specific implementations inside their respective feature.

---

# 3. Understanding the Three Main Layers

## 3.1 Presentation Layer

Location:

`features/auth/presentation/`

Responsibilities:

- Display UI.
- Manage screen states.
- Handle user interactions.
- Dispatch BLoC events.
- Listen to BLoC state changes.
- Call domain use cases through BLoC.

Contains:

- Pages
- Widgets
- BLoC
- Events
- States
- Cubits

Rules:

- Never make HTTP requests directly from widgets.
- Never implement business rules inside widgets.
- Never access data sources directly.
- Never depend on repository implementations.
- Communicate with the Domain Layer through use cases.

## 3.2 Domain Layer

Location:

`features/auth/domain/`

This is the heart of Clean Architecture.

Responsibilities:

- Business rules.
- Business entities.
- Repository contracts.
- Use cases.
- Application-specific business logic.

Contains:

- Entities
- Abstract repositories
- Use cases
- Domain-specific value objects when needed

Rules:

- Pure Dart only.
- No Flutter imports.
- No Dio imports.
- No BLoC imports.
- No JSON serialization dependencies.
- No database dependencies.
- No external infrastructure dependencies.

The Domain Layer must remain independent.

## 3.3 Data Layer

Location:

`features/auth/data/`

Responsibilities:

- Communicate with APIs.
- Read and write local storage.
- Parse JSON.
- Convert data models into entities.
- Implement repository contracts.
- Handle external data sources.

Contains:

- Models
- Remote data sources
- Local data sources
- Repository implementations

Rules:

- Data sources handle external communication.
- Models handle serialization.
- Repository implementations coordinate data sources.
- Convert models into domain entities before returning data to Domain.
- Never expose API response models to Presentation.

---

# 4. Architecture Dependency Rules

This is the most important part of Pure Clean Architecture.

The dependency direction must always point inward.

```text
             PRESENTATION
                   |
                   ▼
                DOMAIN
                   ▲
                   |
                 DATA
```

More precisely:

```text
Presentation ─────► Domain
Data ─────────────► Domain

Domain ───────────► Nothing external
```

Dependency Injection connects the concrete implementations at application startup.

### Allowed Dependencies

| From | To | Allowed |
|---|---|---|
| Presentation | Domain | YES |
| Data | Domain | YES |
| Domain | Presentation | NO |
| Domain | Data | NO |
| Presentation | Data | NO |
| Core infrastructure | Flutter / external libraries | YES |

Important: Core is not automatically independent. Infrastructure components in Core may depend on external packages, but Domain must never depend on them.

---

# 5. Domain Layer Implementation

## 5.1 Entity

File:

`features/auth/domain/entities/user_entity.dart`

```dart
class UserEntity {
  final String id;
  final String name;
  final String email;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
  });
}
```

Entities represent business concepts, not API responses.

Use immutable entities.

## 5.2 Repository Contract

File:

`features/auth/domain/repositories/auth_repository.dart`

```dart
import 'package:dartz/dartz.dart';

import '../entities/user_entity.dart';
import '../../../../core/error/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, UserEntity>> getCurrentUser();
}
```

The repository is an abstraction.

It does not know anything about Dio, API endpoints, or local storage.

## 5.3 Base Use Case

File:

`core/usecase/usecase.dart`

```dart
abstract interface class UseCase<Type, Params> {
  Future<Type> call(Params params);
}

class NoParams {
  const NoParams();
}
```

## 5.4 Login Use Case

File:

`features/auth/domain/usecases/login_usecase.dart`

```dart
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;

  const LoginParams({
    required this.email,
    required this.password,
  });
}

class LoginUseCase
    implements UseCase<Either<Failure, UserEntity>, LoginParams> {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) {
    return repository.login(
      email: params.email,
      password: params.password,
    );
  }
}
```

Every use case should represent one meaningful business operation.

Do not create unnecessary use cases that only wrap trivial operations without adding application-specific value.

---

# 6. Data Layer Implementation

## 6.1 Model

File:

`features/auth/data/models/user_model.dart`

```dart
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}
```

The model converts external data into the structure required by the application.

For more complex systems, use composition and explicit mapping instead of forcing model inheritance.

## 6.2 Remote Data Source

File:

`features/auth/data/datasources/auth_remote_datasource.dart`

```dart
import 'package:dio/dio.dart';

import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await dio.post(
      '/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return UserModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
```

The data source handles API communication only.

Do not place business decisions inside the remote data source.

## 6.3 Repository Implementation

File:

`features/auth/data/repositories/auth_repository_impl.dart`

```dart
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(
        email: email,
        password: password,
      );

      return Right(user);
    } on ServerException {
      return Left(ServerFailure());
    } catch (_) {
      return Left(UnexpectedFailure());
    }
  }

  // Implement the remaining repository methods
  // using the same error-handling strategy.
}
```

Repository responsibilities:

1. Select the appropriate data source.
2. Retrieve external data.
3. Handle expected data-layer exceptions.
4. Map data into domain entities.
5. Return Either with domain-level failures.

Never silently swallow errors.

---

# 7. Error Handling Architecture

Error handling must be centralized and predictable.

Folder:

`core/error/`

## 7.1 Exceptions

Exceptions represent errors originating from infrastructure or data sources.

```dart
class ServerException implements Exception {}

class NetworkException implements Exception {}

class CacheException implements Exception {}

class UnauthorizedException implements Exception {}
```

## 7.2 Failures

Failures represent errors exposed to the Domain and Presentation layers.

```dart
abstract class Failure {
  final String message;

  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure()
      : super('Server error occurred');
}

class NetworkFailure extends Failure {
  const NetworkFailure()
      : super('No internet connection');
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
      : super('Unauthorized access');
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure()
      : super('Something went wrong');
}
```

## 7.3 Error Handling Rules

- Data sources throw infrastructure exceptions.
- Repositories translate exceptions into failures.
- Use cases return the repository result.
- BLoCs handle success and failure.
- UI displays user-friendly messages.

Avoid showing raw server exceptions directly to users.

---

# 8. BLoC Architecture

Folder:

`features/auth/presentation/bloc/login/`

Each independent business workflow should have its own BLoC or Cubit when separation is beneficial.

## 8.1 Login Events

File: `login_event.dart`

```dart
part of 'login_bloc.dart';

sealed class LoginEvent {}

final class LoginRequested extends LoginEvent {
  final String email;
  final String password;

  LoginRequested({
    required this.email,
    required this.password,
  });
}
```

## 8.2 Login States

File: `login_state.dart`

```dart
part of 'login_bloc.dart';

sealed class LoginState {}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

final class LoginSuccess extends LoginState {
  final UserEntity user;

  LoginSuccess(this.user);
}

final class LoginFailureState extends LoginState {
  final String message;

  LoginFailureState(this.message);
}
```

## 8.3 Login BLoC

File: `login_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/login_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase loginUseCase;

  LoginBloc({
    required this.loginUseCase,
  }) : super(LoginInitial()) {
    on<LoginRequested>(_onLoginRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());

    final result = await loginUseCase(
      LoginParams(
        email: event.email,
        password: event.password,
      ),
    );

    result.fold(
      (failure) {
        emit(LoginFailureState(failure.message));
      },
      (user) {
        emit(LoginSuccess(user));
      },
    );
  }
}
```

## BLoC Rules

1. BLoCs must not make direct API calls.
2. BLoCs must not depend on Dio.
3. BLoCs must not depend on repository implementations.
4. BLoCs communicate with Domain through use cases.
5. BLoCs should remain independent of widget lifecycle.
6. Keep events and states immutable.
7. Handle repeated events and concurrent requests intentionally.
8. Use BlocListener for navigation, dialogs, and one-time side effects.
9. Use BlocBuilder for rendering UI.
10. Avoid unnecessary BLoCs for simple local UI state.

Use Cubit when event classes do not provide meaningful value. BLoC and Cubit both fit this architecture.

---

# 9. Presentation UI Implementation

File:

`features/auth/presentation/pages/login_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            // Navigate to the next screen.
          }

          if (state is LoginFailureState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: BlocBuilder<LoginBloc, LoginState>(
          builder: (context, state) {
            final isLoading = state is LoginLoading;

            return Center(
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                        context.read<LoginBloc>().add(
                          LoginRequested(
                            email: 'user@example.com',
                            password: 'password',
                          ),
                        );
                      },
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Login'),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

Real applications must use validated form input rather than hardcoded credentials.

Keep pages focused on layout and presentation.

Move reusable feature-specific components into the feature's widgets directory.

---

# 10. Dependency Injection with GetIt

Dependency Injection is responsible for creating and connecting implementations.

File:

`app/di/injection_container.dart`

```dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External dependencies
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: 'https://api.example.com',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(
    () => LoginUseCase(sl()),
  );

  // BLoCs
  sl.registerFactory(
    () => LoginBloc(loginUseCase: sl()),
  );
}
```

Register dependencies in this order:

1. External dependencies.
2. Core infrastructure.
3. Data sources.
4. Repository implementations.
5. Use cases.
6. BLoCs and Cubits.

Use:

- registerLazySingleton for shared dependencies.
- registerSingleton for eagerly created instances.
- registerFactory for objects that need a fresh instance, such as screen-specific BLoCs.

For larger applications, split dependency registration into feature-specific files:

```text
app/di/
├── injection_container.dart
└── modules/
    ├── core_module.dart
    ├── auth_module.dart
    ├── home_module.dart
    └── profile_module.dart
```

---

# 11. Application Bootstrap

File:

`main.dart`

```dart
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies();

  runApp(const App());
}
```

File:

`app/app.dart`

```dart
import 'package:flutter/material.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
```

The application bootstrap should initialize dependencies and required infrastructure before rendering the application.

Avoid putting feature business logic inside main.dart.

---

# 12. Navigation Architecture

Use GoRouter or another centralized routing solution.

Recommended structure:

```text
app/router/
├── app_router.dart
├── route_names.dart
└── route_guards.dart
```

Rules:

- Keep route definitions centralized.
- Avoid navigation logic inside repositories.
- Keep authentication redirects in routing guards.
- Use BlocListener for navigation triggered by state changes.
- Pass only necessary route arguments.
- Avoid tightly coupling features through navigation.

---

# 13. Networking Architecture

Use a centralized Dio client.

```text
core/network/
├── dio_client.dart
├── network_interceptor.dart
├── network_info.dart
└── api_endpoints.dart
```

Responsibilities:

**DioClient**
- Create configured Dio instance.
- Set base URL.
- Configure timeout.
- Configure headers.

**NetworkInterceptor**
- Attach authentication tokens.
- Log requests in development.
- Handle common response behavior.
- Avoid exposing sensitive information in logs.

**NetworkInfo**
- Check connectivity when required.

**ApiEndpoints**
- Centralize API endpoint definitions.

Rules:

- Never create Dio instances inside widgets.
- Never duplicate API configuration.
- Never hardcode tokens.
- Never expose credentials in source control.
- Keep feature endpoint-specific request logic inside the corresponding data source.

---

# 14. Local Storage Architecture

Storage should be accessed through abstractions.

Example:

```text
core/storage/
├── local_storage.dart
└── secure_storage.dart
```

Use appropriate storage:

- SharedPreferences for simple non-sensitive settings.
- FlutterSecureStorage for authentication tokens and sensitive values.
- SQLite / Drift / Isar for structured local databases when appropriate.

Rules:

- Never access SharedPreferences directly from BLoCs.
- Never access secure storage directly from widgets.
- Keep storage implementations in the Data or infrastructure layer.
- Expose only the required contracts to higher-level layers.

For feature-specific caching, keep cache policies and data sources inside the feature's Data Layer.

---

# 15. Testing Architecture

Testing is mandatory for production-quality development.

Recommended structure:

```text
test/
│
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── login_usecase_test.dart
│   │   │
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl_test.dart
│   │   │
│   │   └── presentation/
│   │       └── bloc/
│   │           └── login_bloc_test.dart
│   │
│   └── home/
│
├── core/
│
└── integration/
```

## Domain Tests

Test:
- Business rules.
- Use cases.
- Validation.
- Expected results.
- Failure handling.

## Data Tests

Test:
- JSON parsing.
- Data source behavior.
- Repository implementation.
- Exception-to-failure mapping.
- Local and remote data interactions.

## BLoC Tests

Test:
- Initial state.
- Loading state.
- Success state.
- Failure state.
- Multiple events.
- Concurrent requests where applicable.

## Widget Tests

Test:
- UI rendering.
- Loading indicators.
- Error messages.
- User interactions.
- Navigation side effects.

Never rely only on manual testing.

---

# 16. Naming Conventions

Follow consistent naming throughout the project.

| Item | Convention | Example |
|---|---|---|
| Files | snake_case | login_bloc.dart |
| Classes | PascalCase | LoginBloc |
| Variables | camelCase | userName |
| Constants | lowerCamelCase | defaultTimeout |
| Events | Feature + Action | LoginRequested |
| States | Feature + Status | LoginLoading |
| Entities | Entity suffix | UserEntity |
| Models | Model suffix | UserModel |
| Repositories | Repository suffix | AuthRepository |
| Implementations | Impl suffix | AuthRepositoryImpl |
| Use cases | UseCase suffix | LoginUseCase |
| Data sources | DataSource suffix | AuthRemoteDataSource |

---

# 17. SOLID Principles

## S — Single Responsibility Principle

A class should have one clear responsibility.

Example:

- BLoC manages presentation state.
- Use case executes a business operation.
- Repository coordinates data access.
- Data source communicates with external systems.

## O — Open/Closed Principle

Classes should be open for extension but closed for unnecessary modification.

Use abstractions to support different implementations.

## L — Liskov Substitution Principle

Implementations must be usable wherever their abstractions are expected without breaking behavior.

## I — Interface Segregation Principle

Avoid large interfaces that force implementations to depend on methods they do not need.

Split repository contracts when different capabilities have distinct responsibilities.

## D — Dependency Inversion Principle

High-level business logic must depend on abstractions, not concrete infrastructure implementations.

---

# 18. Code Quality Standards

Every developer must follow these rules:

1. Use null safety.
2. Prefer immutable classes.
3. Use const constructors wherever possible.
4. Avoid unnecessary nesting.
5. Avoid duplicate code.
6. Extract reusable widgets when they have meaningful reuse.
7. Avoid giant BLoC classes.
8. Keep methods focused.
9. Avoid business logic in UI.
10. Avoid direct API calls outside data sources.
11. Avoid global mutable variables.
12. Avoid unnecessary abstractions.
13. Use meaningful class and variable names.
14. Document complex business rules.
15. Remove unused code and imports.
16. Use consistent formatting.
17. Handle loading, success, empty, and error states.
18. Avoid exposing sensitive data in logs.

Run:

```bash
dart format lib test
flutter analyze
flutter test
```

---

# 19. Feature Development Workflow

Every new feature must follow this development sequence.

### Step 1: Understand Requirements

Identify:

- Feature purpose.
- Business rules.
- API requirements.
- User interactions.
- Expected states.
- Validation rules.
- Error scenarios.

### Step 2: Create Domain Layer

Create:

- Entity.
- Repository contract.
- Use case.
- Parameters and value objects where necessary.

Define business behavior before implementing the UI.

### Step 3: Create Data Layer

Create:

- Model.
- Remote data source.
- Local data source if needed.
- Repository implementation.

Implement external communication and mapping.

### Step 4: Create Presentation Layer

Create:

- BLoC or Cubit.
- Events and states.
- Pages.
- Widgets.

Connect the presentation layer to domain use cases.

### Step 5: Register Dependencies

Register:

- Data sources.
- Repositories.
- Use cases.
- BLoCs.

### Step 6: Write Tests

Test the domain, data, and presentation layers independently.

### Step 7: Validate

Run formatting, static analysis, and automated tests.

### Step 8: Review Architecture

Check dependency rules and remove unnecessary coupling.

---

# 20. Architecture Anti-Patterns

The following practices are prohibited.

| Bad Practice | Correct Approach |
|---|---|
| API calls inside BLoC | Use DataSource |
| API calls inside widgets | Use BLoC |
| Business rules inside widgets | Use Domain |
| Repository implementation inside Domain | Use abstract contract |
| JSON models inside Presentation | Use Entities |
| Direct storage access from UI | Use abstractions |
| One giant BLoC for everything | Separate workflows |
| One global API service for all business logic | Feature-specific data sources |
| Duplicate validation everywhere | Centralize appropriate business rules |
| Circular feature dependencies | Introduce proper abstractions |
| Flutter imports in Domain | Pure Dart |
| Direct dependency on another feature's Data Layer | Use a public contract or application-level coordination |

Do not introduce an abstraction for every single class. Apply Clean Architecture where it provides meaningful separation and maintainability.

---

# 21. Recommended Dependencies

Add only the packages required by the application.

```bash
flutter pub add flutter_bloc
flutter pub add equatable
flutter pub add dartz
flutter pub add dio
flutter pub add get_it
flutter pub add go_router
flutter pub add shared_preferences
flutter pub add flutter_secure_storage
flutter pub add connectivity_plus
```

Development dependencies:

```bash
flutter pub add --dev bloc_test
flutter pub add --dev mocktail
flutter pub add --dev build_runner
flutter pub add --dev flutter_lints
```

Package selection should be reviewed periodically. Avoid adding packages simply because they are popular.

---

# 22. Environment Configuration

Use separate configurations for different environments.

```text
config/
├── development/
├── staging/
└── production/
```

Recommended environment variables:

```text
API_BASE_URL
APP_ENV
API_TIMEOUT
```

Do not commit secrets or private credentials to Git.

Use environment configuration for deployment-specific settings, not as a replacement for secure secret management.

---

# 23. Git and Project Maintenance

Recommended Git structure:

```text
main
develop
feature/auth
feature/home
feature/profile
fix/login-validation
release/1.0.0
```

Commit message examples:

```text
feat: implement authentication
fix: resolve login validation issue
refactor: improve auth repository
test: add login bloc tests
docs: update architecture guide
```

Keep commits focused and review changes before merging.

---

# 24. Final Architecture Rules

These rules are mandatory for every new feature and every future modification.

1. Follow Feature-First folder organization.
2. Maintain three independent architecture layers.
3. Keep Domain completely independent.
4. Use BLoC or Cubit for presentation state.
5. Communicate with Domain through use cases.
6. Define repository contracts in Domain.
7. Implement repository contracts in Data.
8. Keep API communication in data sources.
9. Use models for external data serialization.
10. Use entities for business concepts.
11. Use dependency injection for object creation.
12. Centralize application infrastructure.
13. Avoid cross-feature implementation dependencies.
14. Write tests for important business functionality.
15. Maintain consistent naming and formatting.
16. Do not introduce unnecessary abstractions.
17. Preserve existing functionality when refactoring.
18. Review dependency direction before merging changes.

---

# 25. Definition of Done

A feature is not considered complete until:

- [ ] Domain entities are implemented.
- [ ] Repository contracts are defined.
- [ ] Use cases are implemented where appropriate.
- [ ] Data sources are implemented.
- [ ] Repository implementations are complete.
- [ ] BLoC/Cubit is implemented.
- [ ] Loading, success, empty, and error states are handled.
- [ ] UI is connected to BLoC.
- [ ] Dependencies are registered.
- [ ] Business logic tests pass.
- [ ] BLoC tests pass.
- [ ] Flutter analyzer reports no relevant issues.
- [ ] No forbidden dependency direction exists.
- [ ] Existing functionality is preserved.

---

# 26. Official References

Use the official documentation as the primary technical reference.

- Flutter Architecture Guide: https://docs.flutter.dev/app-architecture/guide
- Flutter Architecture Recommendations: https://docs.flutter.dev/app-architecture/recommendations
- Flutter BLoC: https://bloclibrary.dev/
- Dart Language: https://dart.dev/
- Dio: https://pub.dev/packages/dio
- GetIt: https://pub.dev/packages/get_it
- GoRouter: https://pub.dev/packages/go_router
- Bloc Test: https://pub.dev/packages/bloc_test
- Mocktail: https://pub.dev/packages/mocktail

---

# Conclusion

This project uses Feature-First Pure Clean Architecture with BLoC.

The architecture is designed to maintain clear boundaries between UI, business rules, and external data sources.

**The most important principle:**

Business logic must never depend on Flutter, API clients, databases, or external infrastructure.

Every developer working on this project must follow these standards when creating, modifying, or refactoring features.

The goal is not to create the maximum number of folders or classes. The goal is to maintain a clean dependency direction, clear responsibilities, reusable components, and independently testable business logic.

**Architecture Standard: Flutter + BLoC + Pure Clean Architecture + SOLID + Feature-First Organization.**