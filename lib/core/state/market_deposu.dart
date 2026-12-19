import 'package:flutter/foundation.dart';
import 'package:grooceries/core/constants/mock_data.dart';
import 'package:grooceries/core/models/market.model.dart';

/// Marketlerin ve ürünlerin tek kaynağı. Şimdilik sahte veriyle başlar;
/// sunucu gelince sadece bu sınıfın içi değişecek.
class MarketDeposu extends ChangeNotifier {
  final List<Market> _marketler;

  MarketDeposu([List<Market>? marketler])
    : _marketler = [...(marketler ?? sahteVeritabani)];

  List<Market> get marketler => List.unmodifiable(_marketler);

  Market? bul(String? id) => _marketler.where((m) => m.id == id).firstOrNull;

  /// Market adında veya sattığı ürünlerde arar.
  List<Market> ara(String sorgu) => _marketler
      .where(
        (m) =>
            eslesir(m.ad, sorgu) || m.urunler.any((u) => eslesir(u.ad, sorgu)),
      )
      .toList();

  void acikAyarla(String marketId, bool acik) =>
      _degistir(marketId, (m) => m.kopyala(acik: acik));

  void urunGuncelle(
    String marketId,
    String urunId, {
    double? fiyat,
    bool? stokta,
  }) => _degistir(
    marketId,
    (m) => m.kopyala(
      urunler: [
        for (final u in m.urunler)
          u.id == urunId ? u.kopyala(fiyat: fiyat, stokta: stokta) : u,
      ],
    ),
  );

  void _degistir(String id, Market Function(Market) islem) {
    final i = _marketler.indexWhere((m) => m.id == id);
    if (i == -1) return;
    _marketler[i] = islem(_marketler[i]);
    notifyListeners();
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
