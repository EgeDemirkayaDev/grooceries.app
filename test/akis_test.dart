import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grooceries/core/router/app_router.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:grooceries/core/widgets/harita.dart';
import 'package:grooceries/features/admin/admin_view.dart';
import 'package:grooceries/features/kurye/kurye_view.dart';
import 'package:grooceries/features/oturum/giris_view.dart';
import 'package:grooceries/main.dart';

import 'sahte_sunucu.dart';

void main() {
  testWidgets('sipariş üç ayrı uygulamadan geçer', (t) async {
    final sahte = SahteSunucu();
    sunucu = sahte;
    oturumDeposu.basla();
    // Dar telefon ekranı: taşma olursa test hata verir.
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    Future<void> bas(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> giris(String eposta) async {
      await t.enterText(find.byType(TextFormField).at(0), eposta);
      await t.enterText(find.byType(TextFormField).at(1), 'sifre123');
      await bas(find.text('Giriş'));
    }

    Future<void> uygulama(Widget w, {String? cikisSonrasi}) async {
      await sahte.cikisYap();
      await t.pumpWidget(w);
      await t.pumpAndSettle();
      if (cikisSonrasi != null) await giris(cikisSonrasi);
    }

    const admin = MaterialApp(
      key: Key('admin'),
      home: RolKapisi(gereken: Rol.admin, child: AdminView()),
    );
    const kurye = MaterialApp(
      key: Key('kurye'),
      home: RolKapisi(gereken: Rol.kurye, child: KuryeView()),
    );

    // Müşteri girişsiz gezer, siparişte giriş yapar.
    await uygulama(const GrooceriesApp());
    await bas(find.text('Teslimat konumunu seç'));
    await bas(find.text('Bu konumu kullan'));
    expect(find.text('Sana teslimat yapan marketler'), findsOneWidget);
    await bas(find.text('Nikos Supermarket'));
    await bas(find.text('Ekle').first);
    await bas(find.byTooltip('Artır'));
    await bas(find.byTooltip('Sepet').last);
    await bas(find.text('Siparişi ver'));
    expect(find.text('Telefon gerekli'), findsOneWidget);
    final alanlar = find.byType(TextFormField);
    await t.enterText(alanlar.at(0), 'Ayşe');
    await t.enterText(alanlar.at(1), '25410');
    await t.enterText(alanlar.at(2), 'Merkez 1');
    await bas(find.text('Siparişi ver'));
    await giris('yanlis@test');
    expect(find.text('E-posta veya şifre yanlış'), findsOneWidget);
    await giris('musteri@test');

    // Bu sırada fiyat değişirse sipariş gitmez, müşteri yeni tutarı görür.
    await sahte.urunGuncelle('u1', fiyat: 3);
    await bas(find.text('Siparişi ver'));
    expect(find.textContaining('Fiyatlar değişti'), findsOneWidget);
    expect(find.text('€7.50'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await bas(find.text('Siparişi ver'));
    expect(find.text('Sipariş #1001'), findsOneWidget);

    // Müşteri hesabı admin paneline giremez.
    await uygulama(admin, cikisSonrasi: 'musteri@test');
    expect(find.textContaining('yetkisi yok'), findsOneWidget);

    await uygulama(admin, cikisSonrasi: 'admin@test');
    await bas(find.text('Onayla'));
    await bas(find.text('Kuryeye hazır'));

    // Kurye müşteri bilgisini ancak işi alınca görür.
    await uygulama(kurye, cikisSonrasi: 'kurye@test');
    expect(find.textContaining('Ayşe'), findsNothing);
    await bas(find.text('Teslim aldım, yola çık'));
    expect(find.textContaining('Ayşe'), findsOneWidget);
    expect(find.byType(TeslimatHaritasi), findsOneWidget);
    await sahte.konumYaz(sahte.liste.first.konum);

    await uygulama(const GrooceriesApp());
    goRouter.go('/giris');
    await t.pumpAndSettle();
    goRouter.go('/');
    await t.pumpAndSettle();
    goRouter.push('/giris');
    await t.pumpAndSettle();
    await giris('musteri@test');
    goRouter.push('/siparis/1001');
    await t.pumpAndSettle();
    expect(find.textContaining('haritadan izleyebilirsiniz'), findsOneWidget);

    await uygulama(kurye, cikisSonrasi: 'kurye@test');
    await bas(find.text('Teslim ettim'));
    expect(find.text('Şu anda teslimat yok'), findsOneWidget);
    expect(sahte.konumlar, isEmpty);

    siparisDeposu.birak();
  });
}
