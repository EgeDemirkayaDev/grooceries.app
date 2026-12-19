import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:grooceries/core/models/siparis.model.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// OpenStreetMap gerçek bir uygulama adı istiyor; aşağıdaki geçici ad
/// reddedildiği için ad seçilene kadar kapalı.
const haritaKarolariAcik = false;

/// Harita görselleri ve zorunlu OpenStreetMap kaynak yazısı.
/// Yayına çıkmadan önce ücretli/kotalı bir harita sağlayıcısına geçilmeli;
/// OpenStreetMap'in ücretsiz sunucusu yoğun kullanım için değildir.
List<Widget> haritaKatmanlari() => [
  if (haritaKarolariAcik)
    TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      // Yayında uygulamanın gerçek paket adıyla değiştirilmeli.
      userAgentPackageName: 'com.example.app',
    ),
  const Align(
    alignment: Alignment.bottomRight,
    child: ColoredBox(
      color: Colors.white70,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text('© OpenStreetMap', style: TextStyle(fontSize: 10)),
      ),
    ),
  ),
];

/// Marketi ve müşteriyi aynı haritada gösterir.
class TeslimatHaritasi extends StatelessWidget {
  final Siparis siparis;
  final LatLng? kuryeKonumu;
  const TeslimatHaritasi({super.key, required this.siparis, this.kuryeKonumu});

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.coordinates(
            coordinates: [siparis.marketKonumu, siparis.teslimatKonumu],
            padding: const EdgeInsets.all(48),
            maxZoom: 16,
          ),
        ),
        children: [
          ...haritaKatmanlari(),
          MarkerLayer(
            markers: [
              _isaret(
                siparis.marketKonumu,
                Icons.storefront,
                renkler.primary,
                'Market',
              ),
              if (kuryeKonumu != null)
                _isaret(
                  kuryeKonumu!,
                  Icons.delivery_dining,
                  renkler.tertiary,
                  'Kurye',
                ),
              _isaret(
                siparis.teslimatKonumu,
                Icons.location_on,
                renkler.error,
                'Müşteri',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Marker _isaret(LatLng nokta, IconData ikon, Color renk, String ad) => Marker(
    point: nokta,
    width: 40,
    height: 40,
    alignment: Alignment.topCenter,
    child: Tooltip(
      message: ad,
      child: Icon(ikon, color: renk, size: 40),
    ),
  );
}

/// Telefondaki harita uygulamasında yol tarifi açar.
Future<void> yolTarifiAc(BuildContext context, LatLng hedef) async {
  final mesaj = ScaffoldMessenger.of(context);
  var acildi = false;
  try {
    acildi = await launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '${hedef.latitude},${hedef.longitude}',
      }),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    // Aşağıda kullanıcıya bildirilir.
  }
  if (!acildi) {
    mesaj.showSnackBar(
      const SnackBar(content: Text('Harita uygulaması açılamadı')),
    );
  }
}
