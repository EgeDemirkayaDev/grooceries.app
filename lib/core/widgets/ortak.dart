import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';

String euro(double tutar) => '€${tutar.toStringAsFixed(2)}';

/// Sunucu işlemini yapar; olmazsa nedenini ekranda gösterir ve false döner.
Future<bool> calistir(
  BuildContext context,
  Future<void> Function() islem,
) async {
  final mesaj = ScaffoldMessenger.of(context);
  try {
    await islem();
    return true;
  } on SunucuHatasi catch (h) {
    // Yeni hata, eski bildirimin süresinin dolmasını beklemesin.
    mesaj.clearSnackBars();
    mesaj.showSnackBar(SnackBar(content: Text(h.mesaj)));
    return false;
  }
}

/// Siparişlerini görmek isteyen girişsiz müşteriye gösterilir.
class GirisGerekli extends StatelessWidget {
  const GirisGerekli({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(
      onPressed: () => context.push('/giris'),
      child: const Text('Siparişleriniz için giriş yapın'),
    ),
  );
}

/// İlk veri gelene kadar bekleme, gelmezse hata ve tekrar deneme ekranı.
class Yukleniyor extends StatelessWidget {
  final String? hata;
  final VoidCallback tekrar;
  const Yukleniyor({super.key, required this.hata, required this.tekrar});

  @override
  Widget build(BuildContext context) => Center(
    child: hata == null
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(hata!),
              const SizedBox(height: 12),
              FilledButton(onPressed: tekrar, child: const Text('Tekrar dene')),
            ],
          ),
  );
}

class BosDurum extends StatelessWidget {
  final IconData ikon;
  final String mesaj;
  const BosDurum({super.key, required this.ikon, required this.mesaj});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(mesaj, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// Üzerinde ürün sayısı yazan sepet butonu.
class SepetButonu extends StatelessWidget {
  const SepetButonu({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sepetDeposu,
    builder: (context, _) => IconButton(
      tooltip: 'Sepet',
      onPressed: () => context.push('/sepet'),
      icon: Badge(
        isLabelVisible: sepetDeposu.toplamAdet > 0,
        label: Text('${sepetDeposu.toplamAdet}'),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    ),
  );
}

/// Admin ve kurye ekranlarının ortak sipariş kartı.
class SiparisKarti extends StatelessWidget {
  final Siparis siparis;
  final List<Widget> butonlar;
  final Widget? alt;
  const SiparisKarti({
    super.key,
    required this.siparis,
    this.butonlar = const [],
    this.alt,
  });

  @override
  Widget build(BuildContext context) {
    final s = siparis;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${s.id} · ${s.marketAd}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(euro(s.toplam)),
              ],
            ),
            Text(
              s.durum.etiket,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            const Divider(),
            for (final k in s.kalemler) Text('${k.adet} × ${k.urun.ad}'),
            const SizedBox(height: 8),
            Text('Alınacak: ${s.marketAdres}'),
            Text('Teslimat: ${s.teslimatAdresi}'),
            Text('Müşteri: ${s.musteriAd} · ${s.telefon}'),
            if (butonlar.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: butonlar),
            ],
            if (alt != null) ...[const SizedBox(height: 12), alt!],
          ],
        ),
      ),
    );
  }
}
