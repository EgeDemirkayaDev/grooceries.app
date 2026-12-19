import 'package:flutter/material.dart';
import 'package:grooceries/core/models/market.model.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/market_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:grooceries/core/widgets/harita.dart';
import 'package:grooceries/core/widgets/ortak.dart';
import 'package:grooceries/features/oturum/giris_view.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  @override
  void initState() {
    super.initState();
    marketDeposu.yenile();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, kutu) =>
        kutu.maxWidth >= 900 ? _genis(context) : _dar(context),
  );

  /// Bilgisayar tarayıcısı: siparişler ve marketler yan yana.
  Widget _genis(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Admin paneli'),
      actions: const [CikisButonu()],
    ),
    body: _dinle(
      (context) => Row(
        children: [
          Expanded(flex: 3, child: _siparisler(context)),
          const VerticalDivider(width: 1),
          Expanded(flex: 2, child: _marketler(context)),
        ],
      ),
    ),
  );

  Widget _dar(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Admin paneli'),
        actions: const [CikisButonu()],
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
      body: _dinle(
        (context) =>
            TabBarView(children: [_siparisler(context), _marketler(context)]),
      ),
    ),
  );

  Widget _dinle(WidgetBuilder icerik) => ListenableBuilder(
    listenable: Listenable.merge([siparisDeposu, marketDeposu]),
    builder: (context, _) => icerik(context),
  );

  Widget _siparisler(BuildContext context) {
    if (!siparisDeposu.yuklendi) {
      return Yukleniyor(hata: siparisDeposu.hata, tekrar: siparisDeposu.yenile);
    }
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
                  onPressed: () => calistir(
                    context,
                    () =>
                        siparisDeposu.ilerlet(s.id, SiparisDurumu.hazirlaniyor),
                  ),
                  child: const Text('Onayla'),
                ),
              if (s.durum == SiparisDurumu.hazirlaniyor)
                FilledButton(
                  onPressed: () => calistir(
                    context,
                    () => siparisDeposu.ilerlet(
                      s.id,
                      SiparisDurumu.kuryeBekliyor,
                    ),
                  ),
                  child: const Text('Kuryeye hazır'),
                ),
              if (s.durum.index < SiparisDurumu.yolda.index)
                OutlinedButton(
                  onPressed: () => calistir(
                    context,
                    () => siparisDeposu.ilerlet(s.id, SiparisDurumu.iptal),
                  ),
                  child: const Text('İptal et'),
                ),
              TextButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: SizedBox(
                      width: 700,
                      height: 500,
                      child: ListenableBuilder(
                        listenable: siparisDeposu,
                        builder: (context, _) => TeslimatHaritasi(
                          siparis: s,
                          kuryeKonumu: siparisDeposu.kuryeKonumlari[s.kuryeId],
                        ),
                      ),
                    ),
                  ),
                ),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Haritada gör'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _marketler(BuildContext context) => !marketDeposu.yuklendi
      ? Yukleniyor(hata: marketDeposu.hata, tekrar: marketDeposu.yenile)
      : ListView(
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
                      onChanged: (v) => calistir(
                        context,
                        () => marketDeposu.acikAyarla(m.id, v),
                      ),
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
                                builder: (_) => _FiyatPenceresi(urun: u),
                              ),
                            ),
                            Switch(
                              value: u.stokta,
                              onChanged: (v) => calistir(
                                context,
                                () =>
                                    marketDeposu.urunGuncelle(u.id, stokta: v),
                              ),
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
  final Urun urun;
  const _FiyatPenceresi({required this.urun});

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

  Future<void> _kaydet() async {
    final yeni = double.tryParse(_fiyat.text.trim().replaceAll(',', '.'));
    if (yeni == null || !yeni.isFinite || yeni <= 0) {
      setState(() => _hata = 'Geçerli bir fiyat girin');
      return;
    }
    try {
      await marketDeposu.urunGuncelle(widget.urun.id, fiyat: yeni);
      if (mounted) Navigator.pop(context);
    } on SunucuHatasi catch (h) {
      if (mounted) setState(() => _hata = h.mesaj);
    }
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
