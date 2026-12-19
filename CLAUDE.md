# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Grooceries: İskeçe'deki yerel marketlerden sipariş verilen bir Flutter uygulaması. Tek kod tabanından müşteri, kurye ve admin uygulamaları çıkar; üçü aynı Supabase veritabanını kullanır. Kod içi adlar, yorumlar, arayüz metinleri ve commit mesajları Türkçedir (adlarda Türkçe harf kullanılmaz: `siparisIlerlet`).

## Komutlar

`flutter` PATH'te değilse SDK yolu `android/local.properties` içindeki `flutter.sdk` satırındadır.

```bash
flutter run                                       # müşteri (telefon)
flutter run -t lib/main_kurye.dart                # kurye (telefon)
flutter run -d chrome -t lib/main_admin.dart      # admin paneli (tarayıcı)

flutter analyze
flutter test
flutter test test/depolar_test.dart               # tek dosya
flutter test --plain-name 'arama Türkçe harflere takılmaz'   # tek test

supabase/tests/calistir.sh                        # şema ve erişim kuralları (podman gerekir)
```

Uygulamalar doğrudan gerçek Supabase projesine bağlanır (adres `lib/core/sunucu/supabase_sunucu.dart` içinde); ayrı bir geliştirme ortamı yoktur. Testler ve `calistir.sh` ona dokunmaz.

## Mimari

**Veri akışı:** ekran → depo (`lib/core/state`) → `Sunucu` arayüzü (`lib/core/sunucu/sunucu.dart`) → Supabase.

- `sunucu` global bir `late` değişkendir. Uygulamada `baslat()` `SupabaseSunucu` atar, testler `test/sahte_sunucu.dart` içindeki bellek taklidini atar. `Sunucu`'ya metot eklenince ikisi de güncellenmelidir.
- Depolar global tekil `ChangeNotifier`'lardır (`marketDeposu`, `sepetDeposu`, `siparisDeposu`, `konumDeposu`, `oturumDeposu`); ekranlar `ListenableBuilder` ile dinler. Ayrı bir state yönetimi paketi yoktur.
- Sunucu hataları `SunucuHatasi` olarak gelir. Ekranlar işlemleri `ortak.dart` içindeki `calistir()` ile sarar; o da mesajı SnackBar'da gösterir.
- `oturumDeposu` giriş değişince rolü okur ve `siparisDeposu.dinle(rol)` / `birak()` ile sipariş takibini başlatır veya durdurur. Takip, Realtime bildirimi ve yedek zamanlayıcıdan oluşur. Kurye almadığı işlerin bildirimini yetkisi olmadığı için alamaz, bu yüzden 10 saniyede bir sorar.
- Müşteri uygulaması go_router kullanır ve girişsiz gezilebilir; giriş sipariş verirken istenir. Kurye ve admin uygulamaları router kullanmaz, tek ekranları `RolKapisi` ile korunur.

**İş kuralları veritabanındadır** (`supabase/migrations`). `RolKapisi` ve `SepetDeposu.engel()` yalnızca arayüz kolaylığıdır, güvenlik sınırı değildir.

- Sipariş tabloları istemciden doğrudan yazılamaz. `siparis_ver` fiyatı, bölgeyi ve minimum tutarı sunucuda hesaplayıp denetler; `siparis_ilerlet` role göre izinli aşama geçişlerini belirler.
- Aşamalar: `bekliyor → hazirlaniyor → kurye_bekliyor` (admin), `→ yolda → teslim_edildi` (kurye). Admin yola çıkmadan önce iptal edebilir. Dart'taki `SiparisDurumu` ile SQL'deki `siparis_durumu` eşleşmelidir (`dbAdi`) ve enum sırası takip ekranında kullanılır.
- Kurye, işi almadan önce müşteri bilgisini göremez (`bekleyen_teslimatlar` yalnızca market ve mesafe döner); teslimden sonra erişimi kapanır. Kuryenin yalnızca son konumu, teslimat sürerken tutulur.
- Fonksiyonların `raise exception` metinleri (P0001) kullanıcıya aynen gösterilir; Türkçe ve anlaşılır yazılmalıdır.
- Yeni üye her zaman `musteri` olur. Rol değiştirme yetkisi istemciye bilerek verilmemiştir.
- Migration tüm fonksiyon ve tablo yetkilerini önce geri alır. Yeni tablo veya fonksiyona açıkça `grant` ve RLS kuralı yazılmalı, kuralı `supabase/tests/yetki_testi.sql` içinde denenmelidir.

## Dikkat edilecekler

- `sahte_sunucu.dart` erişim kurallarını taklit etmez; yetki davranışı yalnızca SQL testleriyle doğrulanır.
- `test/akis_test.dart` üç uygulamayı tek akışta 360×740 ekranda dener. Depolar ve `goRouter` global olduğundan durum, uygulamalar arası geçişte korunur.
- Android'de kurye uygulaması `-t` hedefinden anlaşılıp `.kurye` kimliği ve ayrı ad alır (`android/app/build.gradle.kts`). iOS'ta böyle bir ayrım yoktur.
- Harita görselleri `harita.dart` içindeki `haritaKarolariAcik` ile bilerek kapalıdır: OpenStreetMap geçici uygulama adını reddediyor. Gerçek paket adı seçilmeden açılmamalıdır.
