import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:latlong2/latlong.dart';

/// Uygulamanın sunucudan istediği her şey. Gerçeği [SupabaseSunucu]'dur,
/// testler internetsiz bir taklidini kullanır. Hatalar [SunucuHatasi] olarak gelir.
abstract class Sunucu {
  // Oturum
  String? get kullaniciId;
  Stream<void> get oturumDegisimi;
  Future<void> girisYap(String eposta, String sifre);

  /// E-posta onayı gerekiyorsa false döner.
  Future<bool> kayitOl(String eposta, String sifre);
  Future<void> cikisYap();
  Future<Rol> rol();

  // Marketler
  Future<List<Market>> marketler();
  Future<void> marketAcik(String marketId, bool acik);
  Future<void> urunGuncelle(String urunId, {double? fiyat, bool? stokta});

  // Siparişler
  Future<List<Siparis>> siparisler();
  Future<List<BekleyenTeslimat>> bekleyenTeslimatlar();
  Future<String> siparisVer({
    required String marketId,
    required List<SepetKalemi> kalemler,
    required String musteriAd,
    required String telefon,
    required String adres,
    required LatLng konum,
  });
  Future<void> siparisIlerlet(String siparisId, SiparisDurumu yeni);

  // Kurye konumu
  Future<Map<String, LatLng>> kuryeKonumlari();
  Future<void> konumYaz(LatLng konum);
  Future<void> konumSil();

  /// Sipariş veya kurye konumu değiştikçe haber verir.
  Stream<void> degisimler();
}

enum Rol { musteri, kurye, admin }

class SunucuHatasi implements Exception {
  final String mesaj;
  const SunucuHatasi(this.mesaj);
}

/// main fonksiyonunda (veya testte) atanır.
late Sunucu sunucu;
