import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grooceries/core/router/app_router.dart';
import 'package:grooceries/main.dart';

void main() {
  testWidgets('sipariş müşteri, admin ve kurye ekranlarından geçer', (t) async {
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

    Future<void> git(String yol) async {
      goRouter.go(yol);
      await t.pumpAndSettle();
    }

    await t.pumpWidget(const GrooceriesApp());
    await t.pumpAndSettle();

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
    expect(find.text('Sipariş #1001'), findsOneWidget);

    await git('/admin');
    await bas(find.text('Onayla'));
    await bas(find.text('Kuryeye hazır'));
    await bas(find.text('Marketler'));
    expect(find.text('Ege Bakkaliyesi'), findsOneWidget);

    await git('/kurye');
    await bas(find.text('Teslim aldım, yola çık'));

    await git('/siparis/1001');
    expect(find.text('Kuryeniz: Deneme Kurye'), findsOneWidget);

    await git('/kurye');
    await bas(find.text('Teslim ettim'));
    expect(find.text('Şu anda teslimat yok'), findsOneWidget);
  });
}
