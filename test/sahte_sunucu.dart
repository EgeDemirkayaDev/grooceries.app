import 'dart:async';

import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:latlong2/latlong.dart';

import 'ornek_veri.dart';

/// Bellekte çalışan sunucu taklidi. Asıl erişim kuralları burada değil,
/// supabase/tests altında gerçek PostgreSQL ile denenir.
class SahteSunucu implements Sunucu {
  static const roller = {
    'musteri@test': Rol.musteri,
    'kurye@test': Rol.kurye,
    'admin@test': Rol.admin,
  };

  List<Market> liste = [...ornekMarketler];
  final List<Siparis> _siparisler = [];
  final _oturum = StreamController<void>.broadcast();
  final _degisim = StreamController<void>.broadcast();

  @override
  String? kullaniciId;

  @override
  Stream<void> get oturumDegisimi => _oturum.stream;

  @override
  Future<void> girisYap(String eposta, String sifre) async {
    if (!roller.containsKey(eposta)) {
      throw const SunucuHatasi('E-posta veya şifre yanlış');
    }
    kullaniciId = eposta;
    _oturum.add(null);
  }

  @override
  Future<bool> kayitOl(String eposta, String sifre) async => false;

  @override
  Future<void> cikisYap() async {
    kullaniciId = null;
    _oturum.add(null);
  }

  @override
  Future<Rol> rol() async => roller[kullaniciId]!;

  @override
  Future<List<Market>> marketler() async => [...liste];

  @override
  Future<void> marketAcik(String marketId, bool acik) async => liste = [
    for (final m in liste) m.id == marketId ? m.kopyala(acik: acik) : m,
  ];

  @override
  Future<void> urunGuncelle(
    String urunId, {
    double? fiyat,
    bool? stokta,
  }) async => liste = [
    for (final m in liste)
      m.kopyala(
        urunler: [
          for (final u in m.urunler)
            u.id == urunId ? u.kopyala(fiyat: fiyat, stokta: stokta) : u,
        ],
      ),
  ];

  @override
  Future<List<Siparis>> siparisler() async => [
    for (final s in _siparisler.reversed)
      if (roller[kullaniciId] == Rol.admin ||
          s.musteriId == kullaniciId ||
          (s.kuryeId == kullaniciId && s.durum == SiparisDurumu.yolda))
        s,
  ];

  @override
  Future<List<BekleyenTeslimat>> bekleyenTeslimatlar() async => [
    for (final s in _siparisler)
      if (s.durum == SiparisDurumu.kuryeBekliyor)
        BekleyenTeslimat(
          id: s.id,
          marketAd: s.marketAd,
          marketAdres: s.marketAdres,
          mesafeKm: 1,
        ),
  ];

  @override
  Future<String> siparisVer({
    required String marketId,
    required List<SepetKalemi> kalemler,
    required String musteriAd,
    required String telefon,
    required String adres,
    required LatLng konum,
  }) async {
    final m = liste.firstWhere((m) => m.id == marketId);
    final id = '${1001 + _siparisler.length}';
    _siparisler.add(
      Siparis(
        id: id,
        musteriId: kullaniciId!,
        marketAd: m.ad,
        marketAdres: m.adres,
        marketKonumu: m.konum,
        musteriAd: musteriAd,
        telefon: telefon,
        teslimatAdresi: adres,
        teslimatKonumu: konum,
        kalemler: kalemler,
        araToplam: kalemler.fold(0, (t, k) => t + k.tutar),
        teslimatUcreti: m.teslimatUcreti,
        durum: SiparisDurumu.bekliyor,
      ),
    );
    _degisim.add(null);
    return id;
  }

  @override
  Future<void> siparisIlerlet(String siparisId, SiparisDurumu yeni) async {
    final i = _siparisler.indexWhere((s) => s.id == siparisId);
    final s = _siparisler[i];
    _siparisler[i] = Siparis(
      id: s.id,
      musteriId: s.musteriId,
      marketAd: s.marketAd,
      marketAdres: s.marketAdres,
      marketKonumu: s.marketKonumu,
      musteriAd: s.musteriAd,
      telefon: s.telefon,
      teslimatAdresi: s.teslimatAdresi,
      teslimatKonumu: s.teslimatKonumu,
      kalemler: s.kalemler,
      araToplam: s.araToplam,
      teslimatUcreti: s.teslimatUcreti,
      durum: yeni,
      kuryeId: yeni == SiparisDurumu.yolda ? kullaniciId : s.kuryeId,
    );
    _degisim.add(null);
  }

  Map<String, LatLng> konumlar = {};

  @override
  Future<Map<String, LatLng>> kuryeKonumlari() async => konumlar;

  @override
  Future<void> konumYaz(LatLng konum) async =>
      konumlar = {...konumlar, kullaniciId!: konum};

  @override
  Future<void> konumSil() async =>
      konumlar = {...konumlar}..remove(kullaniciId);

  @override
  Stream<void> degisimler() => _degisim.stream;
}
