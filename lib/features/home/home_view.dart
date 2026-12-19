import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';
import 'package:grooceries/features/oturum/giris_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _sorgu = '';

  @override
  void initState() {
    super.initState();
    marketDeposu.yenile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Grooceries',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Siparişlerim',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push('/siparisler'),
          ),
          const SepetButonu(),
          const CikisButonu(),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([marketDeposu, konumDeposu]),
        builder: (context, _) {
          if (!marketDeposu.yuklendi) {
            return Yukleniyor(
              hata: marketDeposu.hata,
              tekrar: marketDeposu.yenile,
            );
          }
          final marketler = marketDeposu.ara(_sorgu, konum: konumDeposu.konum);
          return RefreshIndicator(
            onRefresh: marketDeposu.yenile,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(
                      konumDeposu.konum == null
                          ? 'Teslimat konumunu seç'
                          : 'Teslimat konumun seçildi',
                    ),
                    subtitle: Text(
                      konumDeposu.konum == null
                          ? 'Sana teslimat yapan marketleri gösterelim'
                          : 'Değiştirmek için dokun',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/konum'),
                  ),
                ),
                TextField(
                  onChanged: (v) => setState(() => _sorgu = v),
                  decoration: const InputDecoration(
                    hintText: 'Market veya ürün ara..',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  konumDeposu.konum == null
                      ? "İskeçe'deki marketler"
                      : 'Sana teslimat yapan marketler',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (marketler.isEmpty)
                  BosDurum(
                    ikon: Icons.search_off,
                    mesaj: _sorgu.trim().isEmpty
                        ? 'Bu konuma teslimat yapan market yok'
                        : 'Aramanızla eşleşen market veya ürün yok',
                  ),
                for (final market in marketler) _marketKarti(market),
              ],
            ),
          );
        },
      ),
    );
  }

  String _mesafe(Market market) {
    final konum = konumDeposu.konum;
    if (konum == null) return '';
    return ' · ${mesafeKm(market.konum, konum).toStringAsFixed(1)} km';
  }

  Widget _marketKarti(Market market) => Card(
    child: ListTile(
      leading: Icon(
        Icons.storefront,
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        market.ad,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      subtitle: Text(
        '${market.adres}${_mesafe(market)}\n'
        '${market.acik ? '${market.teslimatDk} dk · min. ${euro(market.minSiparis)}' : 'Şu anda kapalı'}',
      ),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/market/${market.id}'),
    ),
  );
}
