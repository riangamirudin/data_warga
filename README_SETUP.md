# Setup Clean Architecture dengan Dio dan Bloc

Proyek ini sudah dikonfigurasi dengan Clean Architecture menggunakan Dio untuk HTTP client dan Bloc untuk state management.

## Struktur Folder

```
lib/
├── core/                    # Shared utilities dan base classes
│   ├── bloc/               # Base bloc classes
│   ├── constants/          # Constants (API endpoints, dll)
│   ├── di/                 # Dependency injection
│   ├── errors/             # Error handling (exceptions & failures)
│   ├── interceptors/       # Dio interceptors
│   ├── network/            # API client setup
│   └── utils/              # Utility functions & extensions
│
├── data/                   # Data Layer
│   ├── datasources/        # Remote & local data sources
│   ├── models/             # Data models (JSON serializable)
│   └── repositories/       # Repository implementations
│
├── domain/                 # Domain Layer (Business Logic)
│   ├── entities/           # Business entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Use cases
│
└── presentation/           # Presentation Layer (UI)
    ├── bloc/               # Bloc (events, states, bloc)
    ├── pages/              # Screen pages
    └── widgets/            # Reusable widgets
```

## Dependencies yang Digunakan

- **flutter_bloc**: State management
- **dio**: HTTP client
- **equatable**: Value equality
- **get_it**: Dependency injection
- **dartz**: Functional programming (Either type)
- **json_annotation**: JSON serialization
- **freezed_annotation**: Immutable classes (optional)

## Cara Menggunakan

### 1. Update API Base URL

Edit file `lib/core/constants/api_constants.dart` dan ubah `baseUrl` sesuai dengan API Anda.

### 2. Membuat Feature Baru

#### a. Domain Layer (Entities, Repository Interface, Use Case)

**Entity:**
```dart
// lib/domain/entities/example_entity.dart
class ExampleEntity extends BaseEntity {
  final String id;
  final String name;
  
  const ExampleEntity({required this.id, required this.name});
  
  @override
  List<Object?> get props => [id, name];
}
```

**Repository Interface:**
```dart
// lib/domain/repositories/example_repository.dart
abstract class ExampleRepository extends BaseRepository {
  Future<Result<ExampleEntity>> getExample(String id);
}
```

**Use Case:**
```dart
// lib/domain/usecases/get_example_usecase.dart
class GetExampleUseCase {
  final ExampleRepository repository;
  
  GetExampleUseCase(this.repository);
  
  Future<Result<ExampleEntity>> call(String id) async {
    return await repository.getExample(id);
  }
}
```

#### b. Data Layer (Model, DataSource, Repository Implementation)

**Model:**
```dart
// lib/data/models/example_model.dart
@JsonSerializable()
class ExampleModel extends BaseModel<ExampleEntity> {
  final String id;
  final String name;
  
  const ExampleModel({required this.id, required this.name});
  
  factory ExampleModel.fromJson(Map<String, dynamic> json) =>
      _$ExampleModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$ExampleModelToJson(this);
  
  @override
  ExampleEntity toEntity() => ExampleEntity(id: id, name: name);
}
```

**Remote DataSource:**
```dart
// lib/data/datasources/example_remote_datasource.dart
class ExampleRemoteDataSourceImpl implements ExampleRemoteDataSource {
  final ApiClient apiClient;
  
  ExampleRemoteDataSourceImpl(this.apiClient);
  
  @override
  Future<ExampleModel> getExample(String id) async {
    final response = await apiClient.get('/example/$id');
    return ExampleModel.fromJson(response.data);
  }
}
```

**Repository Implementation:**
```dart
// lib/data/repositories/example_repository_impl.dart
class ExampleRepositoryImpl extends BaseRepositoryImpl 
    implements ExampleRepository {
  final ExampleRemoteDataSource remoteDataSource;
  
  ExampleRepositoryImpl(this.remoteDataSource);
  
  @override
  Future<Result<ExampleEntity>> getExample(String id) async {
    try {
      final model = await remoteDataSource.getExample(id);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Terjadi kesalahan'));
    }
  }
}
```

#### c. Presentation Layer (Bloc, Pages)

**Event:**
```dart
// lib/presentation/bloc/example/example_event.dart
abstract class ExampleEvent extends BaseBlocEvent {}

class GetExampleEvent extends ExampleEvent {
  final String id;
  GetExampleEvent(this.id);
  @override
  List<Object> get props => [id];
}
```

**State:**
```dart
// lib/presentation/bloc/example/example_state.dart
abstract class ExampleState extends BaseBlocState {}

class ExampleInitial extends ExampleState {}
class ExampleLoading extends ExampleState {}
class ExampleLoaded extends ExampleState {
  final ExampleEntity example;
  ExampleLoaded(this.example);
}
class ExampleError extends ExampleState {
  final String message;
  ExampleError(this.message);
}
```

**Bloc:**
```dart
// lib/presentation/bloc/example/example_bloc.dart
class ExampleBloc extends BaseBloc<ExampleEvent, ExampleState> {
  final GetExampleUseCase getExampleUseCase;
  
  ExampleBloc({required this.getExampleUseCase}) 
      : super(ExampleInitial()) {
    on<GetExampleEvent>(_onGetExample);
  }
  
  Future<void> _onGetExample(
    GetExampleEvent event,
    Emitter<ExampleState> emit,
  ) async {
    emit(ExampleLoading());
    final result = await getExampleUseCase(event.id);
    result.fold(
      (failure) => emit(ExampleError(failure.message)),
      (example) => emit(ExampleLoaded(example)),
    );
  }
}
```

### 3. Register Dependencies

Tambahkan registrasi di `lib/core/di/injection_container.dart`:

```dart
// Data sources
sl.registerLazySingleton<ExampleRemoteDataSource>(
  () => ExampleRemoteDataSourceImpl(sl()),
);

// Repositories
sl.registerLazySingleton<ExampleRepository>(
  () => ExampleRepositoryImpl(sl()),
);

// Use cases
sl.registerLazySingleton(() => GetExampleUseCase(sl()));

// Bloc
sl.registerFactory(() => ExampleBloc(getExampleUseCase: sl()));
```

### 4. Generate JSON Serialization

Setelah membuat model dengan `@JsonSerializable()`, jalankan:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Authentication

Token authentication sudah dikonfigurasi melalui `AuthInterceptor`. Untuk set token:

```dart
final authInterceptor = sl<ApiClient>().dio.interceptors
    .firstWhere((i) => i is AuthInterceptor) as AuthInterceptor;
authInterceptor.setToken('your_token_here');
```

## Error Handling

Error handling sudah dikonfigurasi di `ApiClient` dan akan otomatis mengkonversi:
- `ServerException` → `ServerFailure`
- `NetworkException` → `NetworkFailure`
- `UnauthorizedException` → `UnauthorizedFailure`

## Logging

Request dan response akan otomatis di-log melalui `LoggingInterceptor`.

## Contoh Implementasi

Lihat implementasi lengkap di:
- `lib/domain/entities/user_entity.dart`
- `lib/data/models/user_model.dart`
- `lib/presentation/bloc/user/user_bloc.dart`
- `lib/presentation/pages/login_page.dart`

