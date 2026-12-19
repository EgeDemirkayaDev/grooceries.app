import 'package:flutter/material.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class AdminView extends StatelessWidget {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Admin paneli'),
        bottom: const TabBar(
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Siparişler'),
            Tab(text: 'Marketler'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([siparisDeposu, marketDeposu]),
        builder: (context, _) =>
            TabBarView(children: [_siparisler(), _marketler(context)]),
      ),
    ),
  );

  Widget _siparisler() {
    final hepsi = siparisDeposu.siparisler;
    if (hepsi.isEmpty) {
      return const BosDurum(ikon: Icons.inbox_outlined, mesaj: 'Sipariş yok');
    }
    final ciro = hepsi
        .where((s) => s.durum == SiparisDurumu.teslimEdildi)
        .fold(0.0, (t, s) => t + s.toplam);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Aktif: ${hepsi.where((s) => !s.durum.bitti).length} · '
          'Teslim edilen tutar: ${euro(ciro)}',
        ),
        const SizedBox(height: 12),
        for (final s in hepsi)
          SiparisKarti(
            siparis: s,
            butonlar: [
              if (s.durum == SiparisDurumu.bekliyor)
                FilledButton(
                  onPressed: () => siparisDeposu.onayla(s.id),
                  child: const Text('Onayla'),
                ),
              if (s.durum == SiparisDurumu.hazirlaniyor)
                FilledButton(
                  onPressed: () => siparisDeposu.hazir(s.id),
                  child: const Text('Kuryeye hazır'),
                ),
              if (s.durum.index < SiparisDurumu.yolda.index)
                OutlinedButton(
                  onPressed: () => siparisDeposu.iptalEt(s.id),
                  child: const Text('İptal et'),
                ),
            ],
          ),
      ],
    );
  }

  Widget _marketler(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      for (final m in marketDeposu.marketler)
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(m.ad),
                subtitle: Text(m.acik ? 'Sipariş alıyor' : 'Kapalı'),
                value: m.acik,
                onChanged: (v) => marketDeposu.acikAyarla(m.id, v),
              ),
              const Divider(height: 1),
              for (final u in m.urunler)
                ListTile(
                  title: Text(u.ad),
                  subtitle: Text(
                    '${euro(u.fiyat)} · ${u.stokta ? 'Stokta' : 'Tükendi'}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Fiyatı değiştir',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => _FiyatPenceresi(market: m, urun: u),
                        ),
                      ),
                      Switch(
                        value: u.stokta,
                        onChanged: (v) =>
                            marketDeposu.urunGuncelle(m.id, u.id, stokta: v),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

class _FiyatPenceresi extends StatefulWidget {
  final Market market;
  final Urun urun;
  const _FiyatPenceresi({required this.market, required this.urun});

  @override
  State<_FiyatPenceresi> createState() => _FiyatPenceresiState();
}

class _FiyatPenceresiState extends State<_FiyatPenceresi> {
  late final _fiyat = TextEditingController(
    text: widget.urun.fiyat.toStringAsFixed(2),
  );
  String? _hata;

  @override
  void dispose() {
    _fiyat.dispose();
    super.dispose();
  }

  void _kaydet() {
    final yeni = double.tryParse(_fiyat.text.trim().replaceAll(',', '.'));
    if (yeni == null || !yeni.isFinite || yeni <= 0) {
      setState(() => _hata = 'Geçerli bir fiyat girin');
      return;
    }
    marketDeposu.urunGuncelle(widget.market.id, widget.urun.id, fiyat: yeni);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.urun.ad),
    content: TextField(
      controller: _fiyat,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: 'Fiyat (€)', errorText: _hata),
      onSubmitted: (_) => _kaydet(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(onPressed: _kaydet, child: const Text('Kaydet')),
    ],
  );
}
