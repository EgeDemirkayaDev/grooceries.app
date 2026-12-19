import 'package:flutter/material.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:latlong2/latlong.dart';

//1.urun kalıbı
class Urun {
  final String id;
  final String ad;
  final double fiyat;
  final bool stokta;

  const Urun({
    required this.ad,
    required this.id,
    required this.fiyat,
    this.stokta = true,
  });

  /// Veritabanında resim olmadığı için simge ürün adından seçilir.
  IconData get ikon {
    final a = ad.toLowerCase();
    if (a.contains('elma')) return Icons.apple;
    if (a.contains('süt ') || a.contains('kola')) return Icons.local_drink;
    if (a.contains('ekme')) return Icons.bakery_dining;
    if (a.contains('cips')) return Icons.fastfood;
    if (a.contains('çikolata')) return Icons.cake;
    return Icons.shopping_basket;
  }

  Urun kopyala({double? fiyat, bool? stokta}) => Urun(
    id: id,
    ad: ad,
    fiyat: fiyat ?? this.fiyat,
    stokta: stokta ?? this.stokta,
  );
}

//2.market kalıbımız
class Market {
  final String id;
  final String ad;
  final String adres;
  final LatLng konum;
  final double teslimatYaricapiKm;
  final double minSiparis;
  final double teslimatUcreti;
  final int teslimatDk;
  final bool acik;
  final List<Urun> urunler; //marketin icindeki urunlerın listesi

  const Market({
    required this.id,
    required this.ad,
    required this.adres,
    required this.konum,
    this.teslimatYaricapiKm = 5,
    required this.urunler,
    this.minSiparis = 5,
    this.teslimatUcreti = 1.5,
    this.teslimatDk = 30,
    this.acik = true,
  });

  bool teslimEder(LatLng hedef) => mesafeKm(konum, hedef) <= teslimatYaricapiKm;

  Market kopyala({bool? acik, List<Urun>? urunler}) => Market(
    id: id,
    ad: ad,
    adres: adres,
    konum: konum,
    teslimatYaricapiKm: teslimatYaricapiKm,
    minSiparis: minSiparis,
    teslimatUcreti: teslimatUcreti,
    teslimatDk: teslimatDk,
    acik: acik ?? this.acik,
    urunler: urunler ?? this.urunler,
  );
}
