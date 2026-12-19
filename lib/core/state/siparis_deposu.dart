import 'package:flutter/foundation.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';

/// Müşteri, admin ve kuryenin ortak kullandığı sipariş listesi.
/// Geçersiz geçişler (ör. onaysız siparişi teslim etmek) yok sayılır, false döner.
class SiparisDeposu extends ChangeNotifier {
  final List<Siparis> _siparisler = [];
  int _sonNo = 1000;

  /// En yeni sipariş en üstte.
  List<Siparis> get siparisler => List.unmodifiable(_siparisler.reversed);

  Siparis? bul(String id) => _siparisler.where((s) => s.id == id).firstOrNull;

  /// Sepeti siparişe çevirir ve sepeti boşaltır. Engel varsa null döner.
  Siparis? olustur(
    SepetDeposu sepet, {
    required String musteriAd,
    required String telefon,
    required String teslimatAdresi,
  }) {
    final market = sepet.market;
    if (market == null || sepet.engel != null) return null;
    final siparis = Siparis(
      id: '${++_sonNo}',
      marketId: market.id,
      marketAd: market.ad,
      marketAdres: market.adres,
      musteriAd: musteriAd,
      telefon: telefon,
      teslimatAdresi: teslimatAdresi,
      kalemler: sepet.kalemler,
      teslimatUcreti: market.teslimatUcreti,
      olusturulma: DateTime.now(),
    );
    _siparisler.add(siparis);
    sepet.bosalt();
    notifyListeners();
    return siparis;
  }

  // Admin
  bool onayla(String id) =>
      _gecis(id, SiparisDurumu.bekliyor, SiparisDurumu.hazirlaniyor);
  bool hazir(String id) =>
      _gecis(id, SiparisDurumu.hazirlaniyor, SiparisDurumu.kuryeBekliyor);

  /// Kurye yola çıktıktan sonra iptal edilemez.
  bool iptalEt(String id) {
    final durum = bul(id)?.durum;
    if (durum == null || durum.index >= SiparisDurumu.yolda.index) return false;
    return _gecis(id, durum, SiparisDurumu.iptal);
  }

  // Kurye
  bool yolaCik(String id, String kuryeAd) => _gecis(
    id,
    SiparisDurumu.kuryeBekliyor,
    SiparisDurumu.yolda,
    kuryeAd: kuryeAd,
  );
  bool teslimEt(String id) =>
      _gecis(id, SiparisDurumu.yolda, SiparisDurumu.teslimEdildi);

  bool _gecis(
    String id,
    SiparisDurumu beklenen,
    SiparisDurumu yeni, {
    String? kuryeAd,
  }) {
    final i = _siparisler.indexWhere((s) => s.id == id);
    if (i == -1 || _siparisler[i].durum != beklenen) return false;
    _siparisler[i] = _siparisler[i].kopyala(durum: yeni, kuryeAd: kuryeAd);
    notifyListeners();
    return true;
  }
}

final siparisDeposu = SiparisDeposu();
