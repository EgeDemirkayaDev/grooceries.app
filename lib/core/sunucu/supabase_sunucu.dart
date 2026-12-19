import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Bu anahtar herkese açıktır, gizli değildir; veriyi veritabanındaki erişim
// kuralları korur. "secret" veya "service_role" anahtarı buraya ASLA yazılmaz.
const _adres = 'https://pwoihqoquyrccrqjzxhf.supabase.co';
const _acikAnahtar = 'sb_publishable_9_3r1vLJ8hGVzSxY8zjEIA_gFvfqKtW';

/// Üç uygulamanın ortak başlangıcı.
Future<void> baslat(Widget uygulama) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: _adres, publishableKey: _acikAnahtar);
  sunucu = SupabaseSunucu(Supabase.instance.client);
  oturumDeposu.basla();
  runApp(uygulama);
}

class SupabaseSunucu implements Sunucu {
  final SupabaseClient _db;
  SupabaseSunucu(this._db);

  @override
  String? get kullaniciId => _db.auth.currentUser?.id;

  @override
  Stream<void> get oturumDegisimi => _db.auth.onAuthStateChange;

  @override
  Future<void> girisYap(String eposta, String sifre) =>
      _dene(() => _db.auth.signInWithPassword(email: eposta, password: sifre));

  @override
  Future<bool> kayitOl(String eposta, String sifre) => _dene(() async {
    final yanit = await _db.auth.signUp(email: eposta, password: sifre);
    return yanit.session != null;
  });

  @override
  Future<void> cikisYap() => _dene(() => _db.auth.signOut());

  @override
  Future<Rol> rol() =>
      _dene(() async => Rol.values.byName(await _db.rpc<String>('rolum')));

  @override
  Future<List<Market>> marketler() => _dene(() async {
    final satirlar = await _db
        .from('marketler')
        .select('*, urunler(*)')
        .order('ad')
        .order('ad', referencedTable: 'urunler');
    return satirlar.map(_market).toList();
  });

  @override
  Future<void> marketAcik(String marketId, bool acik) => _dene(
    () => _db
        .from('marketler')
        .update({'acik': acik})
        .eq('id', marketId)
        .select('id')
        .single(),
  );

  @override
  Future<void> urunGuncelle(String urunId, {double? fiyat, bool? stokta}) =>
      _dene(
        () => _db
            .from('urunler')
            .update({'fiyat': ?fiyat, 'stokta': ?stokta})
            .eq('id', urunId)
            .select('id')
            .single(),
      );

  @override
  Future<List<Siparis>> siparisler() => _dene(() async {
    final satirlar = await _db
        .from('siparisler')
        .select('*, marketler(ad, adres, enlem, boylam), siparis_kalemleri(*)')
        .order('id', ascending: false)
        .limit(100);
    return satirlar.map(_siparis).toList();
  });

  @override
  Future<List<BekleyenTeslimat>> bekleyenTeslimatlar() => _dene(() async {
    final satirlar = await _db.rpc<List<dynamic>>('bekleyen_teslimatlar');
    return [
      for (final s in satirlar.cast<Map<String, dynamic>>())
        BekleyenTeslimat(
          id: '${s['id']}',
          marketAd: s['market_ad'] as String,
          marketAdres: s['market_adres'] as String,
          mesafeKm: _sayi(s['mesafe_km']),
        ),
    ];
  });

  @override
  Future<String> siparisVer({
    required String marketId,
    required List<SepetKalemi> kalemler,
    required String musteriAd,
    required String telefon,
    required String adres,
    required LatLng konum,
  }) => _dene(() async {
    final id = await _db.rpc<int>(
      'siparis_ver',
      params: {
        'p_market_id': marketId,
        'p_kalemler': [
          for (final k in kalemler) {'urun_id': k.urun.id, 'adet': k.adet},
        ],
        'p_ad': musteriAd,
        'p_telefon': telefon,
        'p_adres': adres,
        'p_enlem': konum.latitude,
        'p_boylam': konum.longitude,
      },
    );
    return '$id';
  });

  @override
  Future<void> siparisIlerlet(String siparisId, SiparisDurumu yeni) => _dene(
    () => _db.rpc<void>(
      'siparis_ilerlet',
      params: {'p_id': int.parse(siparisId), 'p_yeni': yeni.dbAdi},
    ),
  );

  @override
  Future<Map<String, LatLng>> kuryeKonumlari() => _dene(() async {
    final satirlar = await _db.from('kurye_konumlari').select();
    return {
      for (final s in satirlar)
        s['kurye_id'] as String: LatLng(_sayi(s['enlem']), _sayi(s['boylam'])),
    };
  });

  @override
  Future<void> konumYaz(LatLng konum) => _dene(
    () => _db.from('kurye_konumlari').upsert({
      'kurye_id': kullaniciId,
      'enlem': konum.latitude,
      'boylam': konum.longitude,
      'guncellenme': DateTime.now().toUtc().toIso8601String(),
    }),
  );

  @override
  Future<void> konumSil() => _dene(() async {
    final id = kullaniciId;
    if (id != null) {
      await _db.from('kurye_konumlari').delete().eq('kurye_id', id);
    }
  });

  @override
  Stream<void> degisimler() {
    late final RealtimeChannel kanal;
    late final StreamController<void> c;
    c = StreamController<void>(
      onListen: () {
        kanal = _db.channel('siparis-takip');
        for (final tablo in ['siparisler', 'kurye_konumlari']) {
          kanal.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: tablo,
            callback: (_) => c.add(null),
          );
        }
        kanal.subscribe();
      },
      onCancel: () => _db.removeChannel(kanal),
    );
    return c.stream;
  }

  Future<T> _dene<T>(Future<T> Function() islem) async {
    try {
      return await islem();
    } on AuthException catch (h) {
      throw SunucuHatasi(switch (h.code) {
        'invalid_credentials' => 'E-posta veya şifre yanlış',
        'email_not_confirmed' => 'Önce e-postanıza gelen bağlantıyı onaylayın',
        'user_already_exists' => 'Bu e-posta zaten kayıtlı',
        'weak_password' => 'Şifre çok zayıf',
        'over_email_send_rate_limit' =>
          'Çok fazla e-posta istendi, sonra tekrar deneyin',
        _ => 'Giriş işlemi başarısız oldu',
      });
    } on PostgrestException catch (h) {
      // P0001: veritabanı fonksiyonlarının Türkçe yazdığı açıklamalar.
      throw SunucuHatasi(
        h.code == 'P0001' ? h.message : 'İşlem yapılamadı, tekrar deneyin',
      );
    } catch (_) {
      throw const SunucuHatasi('Bağlantı kurulamadı');
    }
  }
}

double _sayi(Object? s) => (s as num).toDouble();

Market _market(Map<String, dynamic> m) => Market(
  id: m['id'] as String,
  ad: m['ad'] as String,
  adres: m['adres'] as String,
  konum: LatLng(_sayi(m['enlem']), _sayi(m['boylam'])),
  teslimatYaricapiKm: _sayi(m['teslimat_yaricapi_km']),
  minSiparis: _sayi(m['min_siparis']),
  teslimatUcreti: _sayi(m['teslimat_ucreti']),
  teslimatDk: m['teslimat_dk'] as int,
  acik: m['acik'] as bool,
  urunler: [
    for (final u in (m['urunler'] as List).cast<Map<String, dynamic>>())
      Urun(
        id: u['id'] as String,
        ad: u['ad'] as String,
        fiyat: _sayi(u['fiyat']),
        stokta: u['stokta'] as bool,
      ),
  ],
);

Siparis _siparis(Map<String, dynamic> s) {
  final m = s['marketler'] as Map<String, dynamic>;
  return Siparis(
    id: '${s['id']}',
    musteriId: s['musteri_id'] as String,
    marketAd: m['ad'] as String,
    marketAdres: m['adres'] as String,
    marketKonumu: LatLng(_sayi(m['enlem']), _sayi(m['boylam'])),
    musteriAd: s['musteri_ad'] as String,
    telefon: s['telefon'] as String,
    teslimatAdresi: s['adres'] as String,
    teslimatKonumu: LatLng(_sayi(s['enlem']), _sayi(s['boylam'])),
    araToplam: _sayi(s['ara_toplam']),
    teslimatUcreti: _sayi(s['teslimat_ucreti']),
    durum: SiparisDurumu.values.firstWhere((d) => d.dbAdi == s['durum']),
    kuryeId: s['kurye_id'] as String?,
    kalemler: [
      for (final k
          in (s['siparis_kalemleri'] as List).cast<Map<String, dynamic>>())
        SepetKalemi(
          urun: Urun(
            id: k['urun_id'] as String,
            ad: k['ad'] as String,
            fiyat: _sayi(k['fiyat']),
          ),
          adet: k['adet'] as int,
        ),
    ],
  );
}
