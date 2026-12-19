import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class SepetView extends StatefulWidget {
  const SepetView({super.key});

  @override
  State<SepetView> createState() => _SepetViewState();
}

class _SepetViewState extends State<SepetView> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _telefon = TextEditingController();
  final _adres = TextEditingController();
  bool _gonderiliyor = false;

  @override
  void dispose() {
    _ad.dispose();
    _telefon.dispose();
    _adres.dispose();
    super.dispose();
  }

  Future<void> _siparisVer() async {
    if (!_form.currentState!.validate()) return;
    if (!oturumDeposu.girisYapildi) {
      await context.push('/giris');
      return; // Müşteri giriş yapıp sepetini son kez görerek onaylar.
    }
    setState(() => _gonderiliyor = true);
    await calistir(context, () async {
      // Ekrandaki tutar eskiyse müşteri onaylamadığı bir fiyat ödemesin.
      final gorulen = sepetDeposu.toplam;
      await marketDeposu.yenile();
      if (marketDeposu.hata != null) throw SunucuHatasi(marketDeposu.hata!);
      final konum = konumDeposu.konum;
      final engel = sepetDeposu.engel(konum);
      if (engel != null) throw SunucuHatasi(engel);
      if ((sepetDeposu.toplam - gorulen).abs() > 0.001) {
        throw const SunucuHatasi(
          'Fiyatlar değişti, sepeti tekrar kontrol edin',
        );
      }
      final id = await sunucu.siparisVer(
        marketId: sepetDeposu.market!.id,
        kalemler: sepetDeposu.kalemler,
        musteriAd: _ad.text.trim(),
        telefon: _telefon.text.trim(),
        adres: _adres.text.trim(),
        konum: konum!,
      );
      sepetDeposu.bosalt();
      await siparisDeposu.yenile(); // Takip ekranı siparişi bulabilsin.
      if (mounted) context.pushReplacement('/siparis/$id');
    });
    if (mounted) setState(() => _gonderiliyor = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim')),
      body: ListenableBuilder(
        listenable: Listenable.merge([sepetDeposu, konumDeposu]),
        builder: (context, _) {
          final market = sepetDeposu.market;
          final kalemler = sepetDeposu.kalemler;
          if (market == null || kalemler.isEmpty) {
            return const BosDurum(
              ikon: Icons.shopping_cart_outlined,
              mesaj: 'Sepetiniz boş',
            );
          }
          final engel = sepetDeposu.engel(konumDeposu.konum);
          return Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    market.ad,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final k in kalemler)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(k.urun.ad),
                      subtitle: Text(euro(k.tutar)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Azalt',
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () => sepetDeposu.azalt(k.urun.id),
                          ),
                          Text('${k.adet}'),
                          IconButton(
                            tooltip: 'Artır',
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () =>
                                sepetDeposu.ekle(market.id, k.urun.id),
                          ),
                        ],
                      ),
                    ),
                  const Divider(),
                  _satir('Ara toplam', sepetDeposu.araToplam),
                  _satir('Teslimat', market.teslimatUcreti),
                  _satir('Toplam', sepetDeposu.toplam, kalin: true),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/konum'),
                    icon: const Icon(Icons.location_on_outlined),
                    label: Text(
                      konumDeposu.konum == null
                          ? 'Haritadan konum seç'
                          : 'Konum seçildi · değiştir',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _alan(_ad, 'Ad soyad', TextInputType.name),
                  _alan(_telefon, 'Telefon', TextInputType.phone),
                  _alan(
                    _adres,
                    'Adres (sokak, kapı no, kat)',
                    TextInputType.streetAddress,
                  ),
                  const Text('Ödeme kapıda yapılır.'),
                  const SizedBox(height: 12),
                  if (engel != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        engel,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: engel == null && !_gonderiliyor
                        ? _siparisVer
                        : null,
                    child: const Text('Siparişi ver'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _satir(String ad, double tutar, {bool kalin = false}) {
    final stil = TextStyle(fontWeight: kalin ? FontWeight.bold : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(ad, style: stil),
          Text(euro(tutar), style: stil),
        ],
      ),
    );
  }

  Widget _alan(TextEditingController c, String ad, TextInputType tip) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          keyboardType: tip,
          decoration: InputDecoration(labelText: ad),
          validator: (v) =>
              v == null || v.trim().isEmpty ? '$ad gerekli' : null,
        ),
      );
}
