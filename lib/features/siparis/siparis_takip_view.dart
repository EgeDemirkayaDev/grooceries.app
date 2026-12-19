import 'package:flutter/material.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/widgets/harita.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class SiparisTakipView extends StatelessWidget {
  final String siparisId;
  const SiparisTakipView({super.key, required this.siparisId});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Sipariş #$siparisId')),
    body: ListenableBuilder(
      listenable: Listenable.merge([siparisDeposu, oturumDeposu]),
      builder: (context, _) {
        if (!oturumDeposu.girisYapildi) return const GirisGerekli();
        final s = siparisDeposu.bul(siparisId);
        if (s == null && !siparisDeposu.yuklendi) {
          return Yukleniyor(
            hata: oturumDeposu.hata ?? siparisDeposu.hata,
            tekrar: () {
              oturumDeposu.yenile();
              siparisDeposu.yenile();
            },
          );
        }
        if (s == null) {
          return const BosDurum(
            ikon: Icons.receipt_long_outlined,
            mesaj: 'Sipariş bulunamadı',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (s.durum == SiparisDurumu.iptal)
              const ListTile(
                leading: Icon(Icons.cancel_outlined),
                title: Text('Bu sipariş iptal edildi'),
              )
            else
              for (final adim in SiparisDurumu.values)
                if (adim != SiparisDurumu.iptal) _adim(context, s, adim),
            if (s.durum == SiparisDurumu.yolda)
              SizedBox(
                height: 220,
                child: TeslimatHaritasi(
                  siparis: s,
                  kuryeKonumu: siparisDeposu.kuryeKonumlari[s.kuryeId],
                ),
              ),
            const Divider(height: 32),
            for (final k in s.kalemler)
              ListTile(
                dense: true,
                title: Text('${k.adet} × ${k.urun.ad}'),
                trailing: Text(euro(k.tutar)),
              ),
            ListTile(
              title: const Text('Toplam (teslimat dahil)'),
              trailing: Text(euro(s.toplam)),
            ),
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(s.teslimatAdresi),
            ),
          ],
        );
      },
    ),
  );

  Widget _adim(BuildContext context, Siparis s, SiparisDurumu adim) {
    final renkler = Theme.of(context).colorScheme;
    final gecti = adim.index <= s.durum.index;
    final simdi = adim == s.durum;
    return ListTile(
      leading: Icon(
        gecti ? Icons.check_circle : Icons.radio_button_unchecked,
        color: gecti ? renkler.primary : renkler.outline,
      ),
      title: Text(
        adim.etiket,
        style: TextStyle(fontWeight: simdi ? FontWeight.bold : null),
      ),
      subtitle: simdi && adim == SiparisDurumu.yolda
          ? Text(
              siparisDeposu.kuryeKonumlari.containsKey(s.kuryeId)
                  ? 'Kuryenizi haritadan izleyebilirsiniz'
                  : 'Kuryeniz yola çıktı',
            )
          : null,
    );
  }
}
