import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';

/// Giriş yapan kişi ve rolü. Sipariş takibini de girişe göre başlatır/durdurur.
class OturumDeposu extends ChangeNotifier {
  StreamSubscription<void>? _abonelik;
  String? kullaniciId;

  /// Giriş yapılmış ama henüz öğrenilememişse null'dır.
  Rol? rol;
  String? hata;

  bool get girisYapildi => kullaniciId != null;

  void basla() {
    _abonelik?.cancel();
    _abonelik = sunucu.oturumDegisimi.listen(
      (_) => yenile(),
      onError: (_) {}, // Süresi dolan oturum; kullanıcı yeniden giriş yapar.
    );
    yenile();
  }

  Future<void> yenile() async {
    final id = sunucu.kullaniciId;
    // Anahtar yenilenmesi gibi olaylarda kişi değişmez, yeniden başlatma.
    if (id == kullaniciId && (id == null || rol != null)) return;
    kullaniciId = id;
    rol = null;
    hata = null;
    siparisDeposu.birak();
    notifyListeners();
    if (id == null) return;
    try {
      final yeni = await sunucu.rol();
      if (kullaniciId != id) return;
      rol = yeni;
      siparisDeposu.dinle(yeni);
    } on SunucuHatasi catch (h) {
      if (kullaniciId != id) return;
      hata = h.mesaj;
    }
    notifyListeners();
  }
}

final oturumDeposu = OturumDeposu();
