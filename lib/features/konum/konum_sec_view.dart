import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/core/state/konum_deposu.dart';
import 'package:grooceries/core/widgets/harita.dart';

/// Harita iğnenin altında kaydırılır; ortadaki nokta teslimat konumudur.
class KonumSecView extends StatefulWidget {
  const KonumSecView({super.key});

  @override
  State<KonumSecView> createState() => _KonumSecViewState();
}

class _KonumSecViewState extends State<KonumSecView> {
  final _harita = MapController();
  bool _araniyor = false;

  @override
  void dispose() {
    _harita.dispose();
    super.dispose();
  }

  Future<void> _gps() async {
    setState(() => _araniyor = true);
    try {
      final konum = await gpsKonumu();
      if (mounted) _harita.move(konum, 17);
    } on KonumHatasi catch (h) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(h.mesaj)));
      }
    } finally {
      if (mounted) setState(() => _araniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Teslimat konumu')),
    body: Stack(
      alignment: Alignment.center,
      children: [
        FlutterMap(
          mapController: _harita,
          options: MapOptions(
            initialCenter: konumDeposu.konum ?? iskeceMerkez,
            initialZoom: 15,
          ),
          children: haritaKatmanlari(),
        ),
        // İğnenin ucu tam ortaya gelsin diye yüksekliği kadar yukarıda durur.
        IgnorePointer(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: Icon(
              Icons.location_on,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: _araniyor ? null : _gps,
              icon: const Icon(Icons.my_location),
              label: Text(_araniyor ? 'Konum alınıyor…' : 'Bulunduğum yer'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                konumDeposu.sec(_harita.camera.center);
                context.pop();
              },
              child: const Text('Bu konumu kullan'),
            ),
          ],
        ),
      ),
    ),
  );
}
