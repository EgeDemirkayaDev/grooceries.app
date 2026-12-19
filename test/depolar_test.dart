import 'package:flutter_test/flutter_test.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:latlong2/latlong.dart';

import 'sahte_sunucu.dart';

void main() {
  const kavala = LatLng(40.9396, 24.4069);
  late MarketDeposu marketler;
  late SepetDeposu sepet;

  setUp(() async {
    sunucu = SahteSunucu();
    marketler = MarketDeposu();
    await marketler.yenile();
    sepet = SepetDeposu(marketler);
  });

  test('arama Türkçe harflere takılmaz', () {
    expect(marketler.ara('sut').map((m) => m.id), ['m1', 'm2']);
    expect(marketler.ara('KIRMIZI').map((m) => m.id), ['m1']);
    expect(marketler.ara('yokboyle'), isEmpty);
  });

  test('konuma göre yakındakiler sıralanır, uzaktakiler gizlenir', () {
    List<String> idler(LatLng k) =>
        marketler.ara('', konum: k).map((m) => m.id).toList();
    expect(idler(iskeceMerkez), ['m1', 'm2']);
    expect(idler(const LatLng(41.1430, 24.8875)), ['m2', 'm1']);
    expect(idler(kavala), isEmpty);
  });

  test('sepet toplamı fiyat ve stok değişimini izler', () async {
    sepet.ekle('m1', 'u1');
    sepet.ekle('m1', 'u1');
    expect(sepet.araToplam, 5.0);
    expect(sepet.toplam, 6.5);
    await marketler.urunGuncelle('u1', fiyat: 3);
    expect(sepet.araToplam, 6.0);
    await marketler.urunGuncelle('u1', stokta: false);
    expect(sepet.kalemler, isEmpty);
  });

  test('başka marketten eklemek eski sepeti siler', () {
    sepet.ekle('m1', 'u1');
    expect(sepet.baskaMarketten('m2'), isTrue);
    sepet.ekle('m2', 'u4');
    expect(sepet.kalemler.single.urun.id, 'u4');
  });

  test('tutar, konum ve kapalı market siparişi engeller', () async {
    expect(sepet.engel(iskeceMerkez), 'Sepetiniz boş');
    sepet.ekle('m1', 'u1');
    expect(sepet.engel(iskeceMerkez), contains('Minimum'));
    sepet.ekle('m1', 'u1');
    expect(sepet.engel(null), contains('konum'));
    expect(sepet.engel(kavala), contains('teslimat yapmıyor'));
    expect(sepet.engel(iskeceMerkez), isNull);
    await marketler.acikAyarla('m1', false);
    expect(sepet.engel(iskeceMerkez), contains('kapalı'));
  });
}
