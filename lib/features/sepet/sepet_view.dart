import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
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

  @override
  void dispose() {
    _ad.dispose();
    _telefon.dispose();
    _adres.dispose();
    super.dispose();
  }

  void _siparisVer() {
    if (!_form.currentState!.validate()) return;
    final siparis = siparisDeposu.olustur(
      sepetDeposu,
      musteriAd: _ad.text.trim(),
      telefon: _telefon.text.trim(),
      teslimatAdresi: _adres.text.trim(),
    );
    if (siparis != null) context.pushReplacement('/siparis/${siparis.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sepetim')),
      body: ListenableBuilder(
        listenable: sepetDeposu,
        builder: (context, _) {
          final market = sepetDeposu.market;
          final kalemler = sepetDeposu.kalemler;
          if (market == null || kalemler.isEmpty) {
            return const BosDurum(
              ikon: Icons.shopping_cart_outlined,
              mesaj: 'Sepetiniz boş',
            );
          }
          final engel = sepetDeposu.engel;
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
                  _alan(_ad, 'Ad soyad', TextInputType.name),
                  _alan(_telefon, 'Telefon', TextInputType.phone),
                  _alan(_adres, 'Teslimat adresi', TextInputType.streetAddress),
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
                    onPressed: engel == null ? _siparisVer : null,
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
