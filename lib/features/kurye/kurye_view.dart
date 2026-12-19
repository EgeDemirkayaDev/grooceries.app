import 'package:flutter/material.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class KuryeView extends StatelessWidget {
  /// Giriş sistemi gelince oturum açan kuryenin adı kullanılacak.
  final String kuryeAd;
  const KuryeView({super.key, this.kuryeAd = 'Deneme Kurye'});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Kurye · $kuryeAd')),
    body: ListenableBuilder(
      listenable: siparisDeposu,
      builder: (context, _) {
        final hepsi = siparisDeposu.siparisler;
        final bende = hepsi.where(
          (s) => s.durum == SiparisDurumu.yolda && s.kuryeAd == kuryeAd,
        );
        final bekleyen = hepsi.where(
          (s) => s.durum == SiparisDurumu.kuryeBekliyor,
        );
        if (bende.isEmpty && bekleyen.isEmpty) {
          return const BosDurum(
            ikon: Icons.delivery_dining,
            mesaj: 'Şu anda teslimat yok',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (bende.isNotEmpty) _baslik(context, 'Üzerimdeki teslimatlar'),
            for (final s in bende)
              SiparisKarti(
                siparis: s,
                butonlar: [
                  FilledButton(
                    onPressed: () => siparisDeposu.teslimEt(s.id),
                    child: const Text('Teslim ettim'),
                  ),
                ],
              ),
            if (bekleyen.isNotEmpty) _baslik(context, 'Alınmayı bekleyenler'),
            for (final s in bekleyen)
              SiparisKarti(
                siparis: s,
                butonlar: [
                  FilledButton(
                    onPressed: () => siparisDeposu.yolaCik(s.id, kuryeAd),
                    child: const Text('Teslim aldım, yola çık'),
                  ),
                ],
              ),
          ],
        );
      },
    ),
  );

  Widget _baslik(BuildContext context, String metin) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(metin, style: Theme.of(context).textTheme.titleLarge),
  );
}
