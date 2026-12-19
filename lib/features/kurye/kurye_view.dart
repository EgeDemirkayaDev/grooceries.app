import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/state/siparis_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:grooceries/core/widgets/harita.dart';
import 'package:grooceries/core/widgets/ortak.dart';
import 'package:grooceries/features/oturum/giris_view.dart';
import 'package:latlong2/latlong.dart';

class KuryeView extends StatefulWidget {
  const KuryeView({super.key});

  @override
  State<KuryeView> createState() => _KuryeViewState();
}

/// Kuryenin konumu yalnızca üzerinde teslimat varken ve uygulama açıkken
/// paylaşılır; teslimat bitince silinir.
class _KuryeViewState extends State<KuryeView> {
  StreamSubscription<Position>? _gps;
  bool _paylasim = false;
  String? _konumHatasi;

  Iterable<Siparis> get _uzerimde => siparisDeposu.siparisler.where(
    (s) => s.durum == SiparisDurumu.yolda && s.kuryeId == sunucu.kullaniciId,
  );

  @override
  void initState() {
    super.initState();
    siparisDeposu.addListener(_paylasimiAyarla);
    _paylasimiAyarla();
  }

  @override
  void dispose() {
    siparisDeposu.removeListener(_paylasimiAyarla);
    _gps?.cancel();
    super.dispose();
  }

  Future<void> _paylasimiAyarla() async {
    if (!siparisDeposu.yuklendi) return;
    final gerekli = _uzerimde.isNotEmpty;
    if (gerekli == _paylasim) return;
    _paylasim = gerekli;
    if (!gerekli) {
      await _gps?.cancel();
      _gps = null;
      try {
        await sunucu.konumSil();
      } on SunucuHatasi {
        // Teslimat bitince müşteri zaten göremez; sonraki seferde silinir.
      }
      return;
    }
    try {
      await konumIzni();
      if (!mounted || !_paylasim) return;
      _gps = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(distanceFilter: 20),
      ).listen(_konumGeldi, onError: (_) => _hata('GPS sinyali alınamıyor'));
      _hata(null);
    } on KonumHatasi catch (h) {
      _hata(h.mesaj);
    } catch (_) {
      _hata('GPS kullanılamıyor');
    }
  }

  Future<void> _konumGeldi(Position p) async {
    try {
      await sunucu.konumYaz(LatLng(p.latitude, p.longitude));
      _hata(null);
    } on SunucuHatasi catch (h) {
      _hata(h.mesaj);
    }
  }

  void _hata(String? mesaj) {
    if (mounted && mesaj != _konumHatasi) setState(() => _konumHatasi = mesaj);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Teslimatlar'),
      actions: const [CikisButonu()],
    ),
    body: ListenableBuilder(
      listenable: siparisDeposu,
      builder: (context, _) {
        if (!siparisDeposu.yuklendi) {
          return Yukleniyor(
            hata: siparisDeposu.hata,
            tekrar: siparisDeposu.yenile,
          );
        }
        final bende = _uzerimde.toList();
        final bekleyen = siparisDeposu.bekleyenler;
        if (bende.isEmpty && bekleyen.isEmpty) {
          return const BosDurum(
            ikon: Icons.delivery_dining,
            mesaj: 'Şu anda teslimat yok',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (bende.isNotEmpty) ...[
              if (_konumHatasi != null)
                ListTile(
                  leading: const Icon(Icons.location_off),
                  title: const Text('Müşteri sizi haritada göremiyor'),
                  subtitle: Text(_konumHatasi!),
                  trailing: TextButton(
                    onPressed: () {
                      _gps?.cancel();
                      _paylasim = false;
                      _paylasimiAyarla();
                    },
                    child: const Text('Dene'),
                  ),
                ),
              _baslik('Üzerimdeki teslimatlar'),
            ],
            for (final s in bende)
              SiparisKarti(
                siparis: s,
                butonlar: [
                  FilledButton(
                    onPressed: () => calistir(
                      context,
                      () => siparisDeposu.ilerlet(
                        s.id,
                        SiparisDurumu.teslimEdildi,
                      ),
                    ),
                    child: const Text('Teslim ettim'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => yolTarifiAc(context, s.teslimatKonumu),
                    icon: const Icon(Icons.directions),
                    label: const Text('Yol tarifi'),
                  ),
                ],
                alt: SizedBox(
                  height: 220,
                  child: TeslimatHaritasi(key: ValueKey(s.id), siparis: s),
                ),
              ),
            if (bekleyen.isNotEmpty) _baslik('Alınmayı bekleyenler'),
            for (final b in bekleyen)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '#${b.id} · ${b.marketAd}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('Alınacak: ${b.marketAdres}'),
                      Text(
                        'Teslimat mesafesi: ${b.mesafeKm.toStringAsFixed(1)} km',
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => calistir(
                          context,
                          () =>
                              siparisDeposu.ilerlet(b.id, SiparisDurumu.yolda),
                        ),
                        child: const Text('Teslim aldım, yola çık'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _baslik(String metin) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(metin, style: Theme.of(context).textTheme.titleLarge),
  );
}
