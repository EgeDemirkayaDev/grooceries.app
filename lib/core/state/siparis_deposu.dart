import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:latlong2/latlong.dart';

/// Giriş yapan kişinin görebildiği siparişler. Kimin neyi göreceğine ve hangi
/// aşamaya geçilebileceğine veritabanı karar verir.
class SiparisDeposu extends ChangeNotifier {
  List<Siparis> siparisler = const [];
  List<BekleyenTeslimat> bekleyenler = const [];
  Map<String, LatLng> kuryeKonumlari = const {};
  bool yuklendi = false;
  String? hata;

  Rol? _rol;
  StreamSubscription<void>? _abonelik;
  Timer? _zamanlayici;
  int _istek = 0;

  Siparis? bul(String id) => siparisler.where((s) => s.id == id).firstOrNull;

  void dinle(Rol rol) {
    birak();
    _rol = rol;
    _abonelik = sunucu.degisimler().listen((_) => yenile());
    // Kurye, almadığı işlerin canlı bildirimini alamaz (görme yetkisi yok);
    // bu yüzden sık sorar. Diğerlerinde bağlantı kopmasına karşı yedektir.
    _zamanlayici = Timer.periodic(
      Duration(seconds: rol == Rol.kurye ? 10 : 30),
      (_) => yenile(),
    );
    yenile();
  }

  void birak() {
    _istek++;
    _rol = null;
    _abonelik?.cancel();
    _abonelik = null;
    _zamanlayici?.cancel();
    _zamanlayici = null;
    siparisler = const [];
    bekleyenler = const [];
    kuryeKonumlari = const {};
    yuklendi = false;
    hata = null;
    notifyListeners();
  }

  Future<void> yenile() async {
    final rol = _rol;
    if (rol == null) return;
    final istek = ++_istek;
    try {
      final (yeniSiparisler, yeniKonumlar, yeniBekleyenler) = await (
        sunucu.siparisler(),
        sunucu.kuryeKonumlari(),
        rol == Rol.kurye
            ? sunucu.bekleyenTeslimatlar()
            : Future.value(const <BekleyenTeslimat>[]),
      ).wait;
      if (istek != _istek) return; // Daha yeni bir istek var.
      siparisler = yeniSiparisler;
      kuryeKonumlari = yeniKonumlar;
      bekleyenler = yeniBekleyenler;
      yuklendi = true;
      hata = null;
    } catch (_) {
      if (istek != _istek) return;
      hata = 'Siparişler yüklenemedi';
    }
    notifyListeners();
  }

  Future<void> ilerlet(String id, SiparisDurumu yeni) async {
    try {
      await sunucu.siparisIlerlet(id, yeni);
    } finally {
      await yenile(); // Başkası önce davrandıysa liste de düzelsin.
    }
  }
}

final siparisDeposu = SiparisDeposu();
