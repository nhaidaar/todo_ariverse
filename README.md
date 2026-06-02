# Todo Ariverse

## Tampilan Aplikasi

![Todo Ariverse Demo](AndroidEmulator-Pixel_6_API_31_55542026-06-0202-28-30-ezgif.com-resize.gif)

## Cara Menjalankan Project

1. Clone repository ini.
2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Generate file dengan menjalankan build_runner:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Jalankan aplikasi di Android emulator/device:

   ```bash
   flutter run
   ```

## API yang Dipakai

Aplikasi menggunakan MockAPI sebagai REST API.

- Base URL: `https://6a1875dc1878294b597d2e73.mockapi.io/api/v1`
- Resource: `/todo`

Endpoint yang digunakan:

- `GET /todo` - mengambil daftar todo
- `GET /todo/{id}` - mengambil detail todo
- `POST /todo` - membuat todo baru
- `PUT /todo/{id}` - mengubah todo
- `DELETE /todo/{id}` - menghapus todo

### Setup API

Tidak perlu setup server lokal. API sudah tersedia melalui MockAPI dan langsung dikonfigurasi di `DioClient`.

Field utama yang digunakan:

- `id`: string
- `title`: string
- `description`: string
- `isCompleted`: boolean
- `dueDate`: epoch seconds; `0` berarti tidak ada due date
- `createdAt`: epoch seconds
- `updatedAt`: epoch seconds

## Package Utama

- `flutter_riverpod` - state management dan pemisahan logic dari UI
- `dio` - HTTP client untuk komunikasi dengan MockAPI
- `freezed_annotation` - annotation untuk immutable data model
- `json_annotation` - JSON serialization annotation
- `intl` - formatting tanggal due date
- `pull_to_refresh` - pull-to-refresh pada daftar todo
- `shimmer` - loading placeholder pada daftar todo

Dev dependencies:

- `build_runner` - generate file model
- `freezed` - generate immutable model
- `json_serializable` - generate JSON serialization

## Arsitektur

Project menggunakan pendekatan feature-first clean architecture, terinspirasi dari [resocoder tutorial](https://resocoder.com/2019/08/27/flutter-tdd-clean-architecture-course-1-explanation-project-structure/) dan menggunakan extension [Flutter Feature Scaffolding](https://marketplace.visualstudio.com/items?itemName=KiritchoukC.flutter-clean-architecture)

```text
lib/
  core/
    error/
    network/
    theme/
  features/
    todo/
      data/
        datasources/
        models/
        repositories/
      domain/
        entities/
        repositories/
      presentation/
        pages/
        providers/
        widgets/
  shared/
    widgets/
```