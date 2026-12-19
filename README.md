# Grooceries 🛒

Yerel marketleri ve ürünleri keşfetmeyi kolaylaştırmayı hedefleyen, Flutter ile geliştirilen çapraz platform mobil uygulama.

> **Durum: erken geliştirme aşamasında.** Şu an proje iskeleti, tema, yönlendirme (routing) ve market ana sayfası hazır. Ürün listeleme, arama ve veri katmanı henüz eklenmedi.

## Mevcut yapı

- Flutter ile tek kod tabanından Android, iOS, web ve masaüstü desteği
- [`go_router`](https://pub.dev/packages/go_router) ile sayfa yönlendirme
- Özelleştirilmiş uygulama teması (`lib/core/theme`)
- Özellik tabanlı klasör düzeni (`lib/features/...`)

## Planlananlar

- Ürün ve market listeleme
- Arama ve filtreleme
- State management (Provider / Riverpod / Bloc arasından seçilecek)
- Backend entegrasyonu

## Çalıştırma

```bash
flutter pub get
flutter run
```

## Proje yapısı

```
lib/
  main.dart
  core/
    router/    # go_router yapılandırması
    theme/     # uygulama teması
  features/
    home/      # market ana sayfası
```
