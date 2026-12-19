import 'package:flutter/material.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/sepet_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class MarketDetailView extends StatefulWidget {
  final String marketId;

  const MarketDetailView({super.key, required this.marketId});

  @override
  State<MarketDetailView> createState() => _MarketDetailViewState();
}

class _MarketDetailViewState extends State<MarketDetailView> {
  String _sorgu = '';

  @override
  Widget build(BuildContext context) {
    // Sepet, market deposunu da dinlediği için tek dinleyici yeterli.
    return ListenableBuilder(
      listenable: sepetDeposu,
      builder: (context, _) {
        final market = marketDeposu.bul(widget.marketId);
        if (market == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const BosDurum(
              ikon: Icons.storefront,
              mesaj: 'Market bulunamadı',
            ),
          );
        }
        final urunler = market.urunler
            .where((u) => eslesir(u.ad, _sorgu))
            .toList();
        return Scaffold(
          appBar: AppBar(
            title: Text(market.ad),
            actions: const [SepetButonu()],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              TextField(
                onChanged: (v) => setState(() => _sorgu = v),
                decoration: const InputDecoration(
                  hintText: 'Bu markette ara..',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              if (!market.acik)
                const ListTile(
                  leading: Icon(Icons.schedule),
                  title: Text('Market şu anda kapalı'),
                ),
              if (urunler.isEmpty)
                const BosDurum(
                  ikon: Icons.search_off,
                  mesaj: 'Ürün bulunamadı',
                ),
              for (final urun in urunler) _urunSatiri(market, urun),
            ],
          ),
        );
      },
    );
  }

  Widget _urunSatiri(Market market, Urun urun) {
    final adet = sepetDeposu.adet(urun.id);
    final eklenebilir = market.acik && urun.stokta;
    return ListTile(
      leading: Icon(
        urun.ikon,
        size: 36,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(urun.ad, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(urun.stokta ? euro(urun.fiyat) : 'Tükendi'),
      trailing: adet == 0 || !urun.stokta
          ? FilledButton(
              onPressed: eklenebilir ? () => _ekle(market, urun) : null,
              child: const Text('Ekle'),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Azalt',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => sepetDeposu.azalt(urun.id),
                ),
                Text('$adet'),
                IconButton(
                  tooltip: 'Artır',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: eklenebilir ? () => _ekle(market, urun) : null,
                ),
              ],
            ),
    );
  }

  Future<void> _ekle(Market market, Urun urun) async {
    if (sepetDeposu.baskaMarketten(market.id)) {
      final onay = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sepet boşaltılsın mı?'),
          content: Text(
            'Sepetinizde ${sepetDeposu.market!.ad} ürünleri var. '
            'Devam ederseniz bu ürünler silinir.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Boşalt ve ekle'),
            ),
          ],
        ),
      );
      if (onay != true) return;
    }
    sepetDeposu.ekle(market.id, urun.id);
  }
}
