import 'package:flutter/material.dart';

//1.urun kalıbı
class Urun {
  final String id;
  final String ad;
  final double fiyat;
  final IconData ikon;
  final bool stokta;

  const Urun({
    required this.ad,
    required this.id,
    required this.fiyat,
    required this.ikon,
    this.stokta = true,
  });

  Urun kopyala({double? fiyat, bool? stokta}) => Urun(
    id: id,
    ad: ad,
    ikon: ikon,
    fiyat: fiyat ?? this.fiyat,
    stokta: stokta ?? this.stokta,
  );
}

//2.market kalıbımız
class Market {
  final String id;
  final String ad;
  final String adres;
  final double minSiparis;
  final double teslimatUcreti;
  final int teslimatDk;
  final bool acik;
  final List<Urun> urunler; //marketin icindeki urunlerın listesi

  const Market({
    required this.id,
    required this.ad,
    required this.adres,
    required this.urunler,
    this.minSiparis = 5,
    this.teslimatUcreti = 1.5,
    this.teslimatDk = 30,
    this.acik = true,
  });

  Market kopyala({bool? acik, List<Urun>? urunler}) => Market(
    id: id,
    ad: ad,
    adres: adres,
    minSiparis: minSiparis,
    teslimatUcreti: teslimatUcreti,
    teslimatDk: teslimatDk,
    acik: acik ?? this.acik,
    urunler: urunler ?? this.urunler,
  );
}
