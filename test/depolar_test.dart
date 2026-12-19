import 'package:flutter_test/flutter_test.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';

void main() {
  late MarketDeposu marketler;
  late SepetDeposu sepet;
  late SiparisDeposu siparisler;

  setUp(() {
    marketler = MarketDeposu();
    sepet = SepetDeposu(marketler);
    siparisler = SiparisDeposu();
  });

  Siparis? ver() => siparisler.olustur(
    sepet,
    musteriAd: 'Test',
    telefon: '123',
    teslimatAdresi: 'Adres',
  );

  test('arama Türkçe harflere takılmaz', () {
    expect(marketler.ara('sut').map((m) => m.id), ['m1', 'm2']);
    expect(marketler.ara('KIRMIZI').map((m) => m.id), ['m1']);
    expect(marketler.ara('yokboyle'), isEmpty);
  });

  test('sepet toplamı fiyat ve stok değişimini izler', () {
    sepet.ekle('m1', 'u1');
    sepet.ekle('m1', 'u1');
    expect(sepet.araToplam, 5.0);
    expect(sepet.toplam, 6.5);
    marketler.urunGuncelle('m1', 'u1', fiyat: 3);
    expect(sepet.araToplam, 6.0);
    marketler.urunGuncelle('m1', 'u1', stokta: false);
    expect(sepet.kalemler, isEmpty);
  });

  test('başka marketten eklemek eski sepeti siler', () {
    sepet.ekle('m1', 'u1');
    expect(sepet.baskaMarketten('m2'), isTrue);
    sepet.ekle('m2', 'u4');
    expect(sepet.kalemler.single.urun.id, 'u4');
  });

  test('minimum tutar ve kapalı market siparişi engeller', () {
    sepet.ekle('m1', 'u1');
    expect(ver(), isNull);
    sepet.ekle('m1', 'u1');
    marketler.acikAyarla('m1', false);
    expect(ver(), isNull);
    marketler.acikAyarla('m1', true);
    expect(ver(), isNotNull);
    expect(sepet.kalemler, isEmpty);
  });

  test('sipariş aşamaları atlanamaz, fiyat sonradan değişmez', () {
    sepet.ekle('m1', 'u1');
    sepet.ekle('m1', 'u1');
    final id = ver()!.id;
    marketler.urunGuncelle('m1', 'u1', fiyat: 99);
    expect(siparisler.bul(id)!.toplam, 6.5);

    expect(siparisler.teslimEt(id), isFalse);
    expect(siparisler.yolaCik(id, 'A'), isFalse);
    expect(siparisler.onayla(id), isTrue);
    expect(siparisler.hazir(id), isTrue);
    expect(siparisler.yolaCik(id, 'A'), isTrue);
    expect(siparisler.yolaCik(id, 'B'), isFalse);
    expect(siparisler.iptalEt(id), isFalse);
    expect(siparisler.teslimEt(id), isTrue);
    expect(siparisler.bul(id)!.kuryeAd, 'A');
    expect(siparisler.iptalEt(id), isFalse);
  });
}
