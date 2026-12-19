# Grooceries 🛒

Yerel marketleri ve ürünleri keşfetmeyi kolaylaştırmayı hedefleyen, Flutter ile geliştirilen çapraz platform mobil uygulama.

> **Durum: geliştirme aşamasında.** Üç uygulama ortak Supabase veritabanını kullanır. Harita görselleri, kalıcı uygulama adı seçilene kadar kapalıdır.

## Üç uygulama, tek kod

| Uygulama | Nerede | Çalıştırma |
| --- | --- | --- |
| Müşteri | Telefon | `flutter run` |
| Kurye | Telefon | `flutter run -t lib/main_kurye.dart` |
| Admin paneli | Tarayıcı | `flutter run -d chrome -t lib/main_admin.dart` |

Müşteriler uygulamadan üye olur. Kurye ve admin rolleri veritabanında `profiller.rol` alanından verilir.

## Veritabanı

Şema ve erişim kuralları `supabase/migrations` içinde. Kuralları yerelde denemek için (podman gerekir):

```bash
supabase/tests/calistir.sh
```

## Proje yapısı

```
lib/
  main.dart, main_kurye.dart, main_admin.dart
  core/
    models/    # Market, Urun, Siparis
    state/     # market, sepet, sipariş, konum ve oturum depoları
    sunucu/    # sunucu arayüzü ve Supabase bağlantısı
    widgets/   # ortak bileşenler ve harita
  features/    # ekranlar
supabase/      # veritabanı şeması ve testleri
```

## Testler

```bash
flutter test
```
