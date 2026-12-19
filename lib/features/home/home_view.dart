import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _sorgu = '';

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
          if (kDebugMode)
            PopupMenuButton<String>(
              tooltip: 'Geliştirici paneli',
              onSelected: (yol) => context.push(yol),
              itemBuilder: (_) => const [
                PopupMenuItem(value: '/admin', child: Text('Admin paneli')),
                PopupMenuItem(value: '/kurye', child: Text('Kurye ekranı')),
              ],
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: marketDeposu,
        builder: (context, _) {
          final marketler = marketDeposu.ara(_sorgu);
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              TextField(
                onChanged: (v) => setState(() => _sorgu = v),
                decoration: const InputDecoration(
                  hintText: 'Market veya ürün ara..',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "İskeçe'deki marketler",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              if (marketler.isEmpty)
                const BosDurum(
                  ikon: Icons.search_off,
                  mesaj: 'Aramanızla eşleşen market veya ürün yok',
                ),
              for (final market in marketler) _marketKarti(market),
            ],
          );
        },
      ),
    );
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
        '${market.adres}\n'
        '${market.acik ? '${market.teslimatDk} dk · min. ${euro(market.minSiparis)}' : 'Şu anda kapalı'}',
      ),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/market/${market.id}'),
    ),
  );
}
