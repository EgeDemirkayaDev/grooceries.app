import 'package:grooceries/core/models/market.model.dart';
import 'package:latlong2/latlong.dart';

/// Siparişin geçtiği aşamalar. Sıra önemli: müşteri takip ekranı bu sırayı
/// kullanır. [iptal] akışın dışındadır.
enum SiparisDurumu {
  bekliyor('Onay bekliyor', 'bekliyor'),
  hazirlaniyor('Hazırlanıyor', 'hazirlaniyor'),
  kuryeBekliyor('Kurye bekliyor', 'kurye_bekliyor'),
  yolda('Yolda', 'yolda'),
  teslimEdildi('Teslim edildi', 'teslim_edildi'),
  iptal('İptal edildi', 'iptal');

  final String etiket;
  final String dbAdi;
  const SiparisDurumu(this.etiket, this.dbAdi);

  bool get bitti => this == teslimEdildi || this == iptal;
}

/// Sepetteki veya siparişteki tek satır: bir ürün ve adedi.
class SepetKalemi {
  final Urun urun;
  final int adet;

  const SepetKalemi({required this.urun, required this.adet});

  double get tutar => urun.fiyat * adet;
}

class Siparis {
  final String id;
  final String musteriId;
  final String marketAd;
  final String marketAdres;
  final LatLng marketKonumu;
  final String musteriAd;
  final String telefon;
  final String teslimatAdresi;
  final LatLng teslimatKonumu;
  final List<SepetKalemi> kalemler;
  final double araToplam;
  final double teslimatUcreti;
  final SiparisDurumu durum;
  final String? kuryeId;

  const Siparis({
    required this.id,
    required this.musteriId,
    required this.marketAd,
    required this.marketAdres,
    required this.marketKonumu,
    required this.musteriAd,
    required this.telefon,
    required this.teslimatAdresi,
    required this.teslimatKonumu,
    required this.kalemler,
    required this.araToplam,
    required this.teslimatUcreti,
    required this.durum,
    this.kuryeId,
  });

  double get toplam => araToplam + teslimatUcreti;
}

/// Kuryenin henüz almadığı iş. Müşteri bilgisi bilerek yoktur.
class BekleyenTeslimat {
  final String id;
  final String marketAd;
  final String marketAdres;
  final double mesafeKm;

  const BekleyenTeslimat({
    required this.id,
    required this.marketAd,
    required this.marketAdres,
    required this.mesafeKm,
  });
}
