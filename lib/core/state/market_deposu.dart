import 'package:flutter/foundation.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:latlong2/latlong.dart';

/// Sunucudan okunan marketler ve ürünleri.
class MarketDeposu extends ChangeNotifier {
  List<Market> _marketler = const [];
  bool yuklendi = false;
  String? hata;

  List<Market> get marketler => _marketler;

  Future<void> yenile() async {
    try {
      _marketler = await sunucu.marketler();
      yuklendi = true;
      hata = null;
    } on SunucuHatasi catch (h) {
      hata = h.mesaj;
    }
    notifyListeners();
  }

  Market? bul(String? id) => _marketler.where((m) => m.id == id).firstOrNull;

  /// Market adında veya sattığı ürünlerde arar. Konum verilirse yalnızca oraya
  /// teslimat yapanları, yakından uzağa sıralı döner.
  List<Market> ara(String sorgu, {LatLng? konum}) {
    final sonuc = _marketler
        .where(
          (m) =>
              (konum == null || m.teslimEder(konum)) &&
              (eslesir(m.ad, sorgu) ||
                  m.urunler.any((u) => eslesir(u.ad, sorgu))),
        )
        .toList();
    if (konum != null) {
      sonuc.sort(
        (a, b) => mesafeKm(a.konum, konum).compareTo(mesafeKm(b.konum, konum)),
      );
    }
    return sonuc;
  }

  Future<void> acikAyarla(String marketId, bool acik) async {
    await sunucu.marketAcik(marketId, acik);
    await yenile();
  }

  Future<void> urunGuncelle(
    String urunId, {
    double? fiyat,
    bool? stokta,
  }) async {
    await sunucu.urunGuncelle(urunId, fiyat: fiyat, stokta: stokta);
    await yenile();
  }
}

/// Türkçe harflere duyarsız arama: "sut" yazınca "Süt" bulunur.
bool eslesir(String metin, String sorgu) =>
    _sadelestir(metin).contains(_sadelestir(sorgu.trim()));

String _sadelestir(String s) {
  const harfler = {'ı': 'i', 'ğ': 'g', 'ü': 'u', 'ş': 's', 'ö': 'o', 'ç': 'c'};
  // 'İ' toLowerCase ile iki karaktere dönüştüğü için önce değiştirilir.
  return s
      .replaceAll('İ', 'i')
      .toLowerCase()
      .split('')
      .map((h) => harfler[h] ?? h)
      .join();
}

final marketDeposu = MarketDeposu();
