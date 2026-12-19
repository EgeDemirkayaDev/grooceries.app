import 'package:flutter/foundation.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:latlong2/latlong.dart';

/// Sepet tek bir markete aittir, çünkü siparişi tek market hazırlar.
/// Sadece ürün id'si ve adet tutulur; fiyat her zaman marketten okunur.
class SepetDeposu extends ChangeNotifier {
  final MarketDeposu _marketler;
  final Map<String, int> _adetler = {};
  String? _marketId;

  SepetDeposu(this._marketler) {
    // Admin fiyat veya stok değiştirirse sepet de yenilensin.
    _marketler.addListener(notifyListeners);
  }

  Market? get market => _marketler.bul(_marketId);

  List<SepetKalemi> get kalemler => [
    for (final u in market?.urunler ?? const <Urun>[])
      if (u.stokta && adet(u.id) > 0) SepetKalemi(urun: u, adet: adet(u.id)),
  ];

  int adet(String urunId) => _adetler[urunId] ?? 0;
  int get toplamAdet => kalemler.fold(0, (t, k) => t + k.adet);
  double get araToplam => kalemler.fold(0, (t, k) => t + k.tutar);
  double get toplam => araToplam + (market?.teslimatUcreti ?? 0);

  /// Sipariş verilemiyorsa nedenini, verilebiliyorsa null döner.
  String? engel(LatLng? konum) {
    final m = market;
    if (m == null || kalemler.isEmpty) return 'Sepetiniz boş';
    if (!m.acik) return '${m.ad} şu anda kapalı';
    if (konum == null) return 'Teslimat konumunuzu seçin';
    if (!m.teslimEder(konum)) return '${m.ad} bu konuma teslimat yapmıyor';
    if (araToplam < m.minSiparis) {
      return 'Minimum sipariş tutarı €${m.minSiparis.toStringAsFixed(2)}';
    }
    return null;
  }

  bool baskaMarketten(String marketId) =>
      kalemler.isNotEmpty && _marketId != marketId;

  /// Sepet başka bir markete aitse önce boşaltılır; onayı ekran sorar.
  void ekle(String marketId, String urunId) {
    if (_marketId != marketId) _adetler.clear();
    _marketId = marketId;
    _adetler[urunId] = adet(urunId) + 1;
    notifyListeners();
  }

  void azalt(String urunId) {
    final yeni = adet(urunId) - 1;
    yeni > 0 ? _adetler[urunId] = yeni : _adetler.remove(urunId);
    notifyListeners();
  }

  void bosalt() {
    _adetler.clear();
    _marketId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _marketler.removeListener(notifyListeners);
    super.dispose();
  }
}

final sepetDeposu = SepetDeposu(marketDeposu);
