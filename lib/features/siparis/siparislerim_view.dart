import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class SiparislerimView extends StatelessWidget {
  const SiparislerimView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Siparişlerim')),
    body: ListenableBuilder(
      listenable: Listenable.merge([siparisDeposu, oturumDeposu]),
      builder: (context, _) {
        if (!oturumDeposu.girisYapildi) {
          return const GirisGerekli();
        }
        if (!siparisDeposu.yuklendi) {
          return Yukleniyor(
            hata: oturumDeposu.hata ?? siparisDeposu.hata,
            tekrar: () {
              oturumDeposu.yenile();
              siparisDeposu.yenile();
            },
          );
        }
        final siparisler = siparisDeposu.siparisler
            .where((s) => s.musteriId == oturumDeposu.kullaniciId)
            .toList();
        if (siparisler.isEmpty) {
          return const BosDurum(
            ikon: Icons.receipt_long_outlined,
            mesaj: 'Henüz siparişiniz yok',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final s in siparisler)
              Card(
                child: ListTile(
                  title: Text('#${s.id} · ${s.marketAd}'),
                  subtitle: Text('${s.durum.etiket} · ${euro(s.toplam)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/siparis/${s.id}'),
                ),
              ),
          ],
        );
      },
    ),
  );
}
