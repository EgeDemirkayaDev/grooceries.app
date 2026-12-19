import 'package:grooceries/core/models/market.model.dart';

/// Siparişin geçtiği aşamalar. Sıra önemli: müşteri takip ekranı bu sırayı
/// kullanır. [iptal] akışın dışındadır.
enum SiparisDurumu {
  bekliyor('Onay bekliyor'),
  hazirlaniyor('Hazırlanıyor'),
  kuryeBekliyor('Kurye bekliyor'),
  yolda('Yolda'),
  teslimEdildi('Teslim edildi'),
  iptal('İptal edildi');

  final String etiket;
  const SiparisDurumu(this.etiket);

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
  final String marketId;
  final String marketAd;
  final String marketAdres;
  final String musteriAd;
  final String telefon;
  final String teslimatAdresi;
  final List<SepetKalemi> kalemler;
  final double teslimatUcreti;
  final DateTime olusturulma;
  final SiparisDurumu durum;
  final String? kuryeAd;

  const Siparis({
    required this.id,
    required this.marketId,
    required this.marketAd,
    required this.marketAdres,
    required this.musteriAd,
    required this.telefon,
    required this.teslimatAdresi,
    required this.kalemler,
    required this.teslimatUcreti,
    required this.olusturulma,
    this.durum = SiparisDurumu.bekliyor,
    this.kuryeAd,
  });

  double get araToplam => kalemler.fold(0, (t, k) => t + k.tutar);
  double get toplam => araToplam + teslimatUcreti;

  Siparis kopyala({SiparisDurumu? durum, String? kuryeAd}) => Siparis(
    id: id,
    marketId: marketId,
    marketAd: marketAd,
    marketAdres: marketAdres,
    musteriAd: musteriAd,
    telefon: telefon,
    teslimatAdresi: teslimatAdresi,
    kalemler: kalemler,
    teslimatUcreti: teslimatUcreti,
    olusturulma: olusturulma,
    durum: durum ?? this.durum,
    kuryeAd: kuryeAd ?? this.kuryeAd,
  );
}
