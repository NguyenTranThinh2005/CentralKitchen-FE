# Central Kitchen F&B Supply Chain Management (FE MVP)

Dự án Flutter scaffold cho hệ thống Central Kitchen F&B Supply Chain Management. 

---

## 🏗️ Kiến trúc dự án (Feature-First)

Hệ thống được thiết kế theo cấu trúc **Feature-First** (phân chia theo tính năng). Cấu trúc này giúp các developer làm việc độc lập trên từng folder tính năng mà không lo bị xung đột code khi commit (merge conflicts).

```text
lib/
├── core/
│   ├── di/
│   │   └── injection.dart          # Cấu hình dependency injection (GetIt + Injectable)
│   ├── network/
│   │   └── api_client.dart         # Base API Client (Dio + JWT Interceptor)
│   └── theme/
│       └── order_status_colors.dart # Hệ thống màu sắc trạng thái đơn hàng (Created, Accepted,...)
├── features/
│   ├── auth/                       # Tính năng đăng nhập
│   │   └── presentation/
│   │       └── pages/
│   │           └── login_page.dart
│   ├── store/                      # Tính năng cho Nhân viên cửa hàng
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       ├── api_store_repository.dart
│   │       │   └── mock_store_repository.dart
│   │   ├── domain/
│   │   │   └── repositories/
│   │   │       └── store_repository.dart
│   │   └── presentation/
│   │       └── cubit/
│   │           ├── store_order_cubit.dart
│   │           └── store_order_state.dart
│   ├── kitchen/                    # Tính năng cho Nhân viên bếp
│   │   └── presentation/
│   │       └── pages/
│   │           └── kitchen_dashboard_page.dart
│   └── manager/                    # Tính năng cho Quản lý
│       └── presentation/
│           └── pages/
│               └── manager_dashboard_page.dart
├── models/                         # Các models dữ liệu cốt lõi dùng chung
│   ├── order.dart
│   ├── product.dart
│   └── user.dart
└── main.dart                       # Entry point của ứng dụng
```

---

## 🛠️ Hướng dẫn tích hợp Mock Data vào Repository Pattern

Để 2 team Front-End (FE) có thể bắt đầu code giao diện ngay lập tức mà không phải chờ Back-End (BE) hoàn thành API, dự án sử dụng **Repository Pattern** kết hợp với **GetIt + Injectable Environments**.

### 1. Ý tưởng cốt lõi
Chúng ta định nghĩa interface `StoreRepository` làm hợp đồng (contract).
- `MockStoreRepository` sẽ đọc dữ liệu từ file JSON cục bộ (`assets/mock_data/`).
- `ApiStoreRepository` sẽ gọi API thực tế qua `ApiClient` (Dio).

Cả hai cùng implement `StoreRepository`. Nhờ Dependency Injection, Cubit/UI chỉ giao tiếp thông qua interface `StoreRepository` mà không cần biết dữ liệu đến từ đâu.

### 2. Gán môi trường bằng Injectable Annotations

- **Mock Repository (Môi trường phát triển - dev):**
  ```dart
  @Environment(Environment.dev)
  @LazySingleton(as: StoreRepository)
  class MockStoreRepository implements StoreRepository { ... }
  ```
- **Real API Repository (Môi trường sản xuất - prod):**
  ```dart
  @Environment(Environment.prod)
  @LazySingleton(as: StoreRepository)
  class ApiStoreRepository implements StoreRepository { ... }
  ```

### 3. Cách chuyển đổi nhanh giữa Mock và Real API
Trong file `lib/main.dart`, bạn có thể chỉ định môi trường khi khởi tạo dependencies.

```dart
// Để chạy MOCK DATA:
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo dependencies với môi trường 'dev' để tiêm Mock Repository
  configureDependencies(environment: Environment.dev);
  runApp(const MyApp());
}

// Để chạy REAL API:
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo dependencies với môi trường 'prod' để tiêm Api Repository
  configureDependencies(environment: Environment.prod);
  runApp(const MyApp());
}
```

*Lưu ý: Để hỗ trợ truyền tham số `environment`, chúng ta đã sửa hàm `configureDependencies` trong `lib/core/di/injection.dart`:*
```dart
void configureDependencies({String? environment}) => getIt.init(environment: environment);
```

---

## 🚀 Các lệnh cần chạy để code generator hoạt động

Vì dự án sử dụng `injectable_generator` để tự động tạo mã nguồn cho Dependency Injection, bạn cần chạy build runner mỗi khi thêm class mới có sử dụng các annotation như `@injectable`, `@lazySingleton`, v.v.

### Chạy sinh mã nguồn tự động (Một lần):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Chạy tự động theo dõi và sinh mã nguồn khi file thay đổi (Watch mode):
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```
