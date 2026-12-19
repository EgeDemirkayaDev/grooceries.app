import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

const iskeceMerkez = LatLng(41.1349, 24.8880);

double mesafeKm(LatLng a, LatLng b) =>
    const Distance(roundResult: false).distance(a, b) / 1000;

/// Müşterinin teslimat konumu. Seçilene kadar null'dır.
class KonumDeposu extends ChangeNotifier {
  LatLng? _konum;
  LatLng? get konum => _konum;

  void sec(LatLng? konum) {
    _konum = konum;
    notifyListeners();
  }
}

/// Konum kapalıysa veya izin yoksa nedenini [KonumHatasi] olarak fırlatır.
Future<void> konumIzni() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const KonumHatasi('Telefonun konum özelliği kapalı');
  }
  var izin = await Geolocator.checkPermission();
  if (izin == LocationPermission.denied) {
    izin = await Geolocator.requestPermission();
  }
  if (izin == LocationPermission.deniedForever) {
    throw const KonumHatasi('Konum iznini telefon ayarlarından açın');
  }
  if (izin == LocationPermission.denied) {
    throw const KonumHatasi('Konum izni verilmedi');
  }
}

/// Telefonun GPS konumunu bir kez okur.
Future<LatLng> gpsKonumu() async {
  try {
    await konumIzni();
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(p.latitude, p.longitude);
  } on KonumHatasi {
    rethrow;
  } catch (_) {
    throw const KonumHatasi('Konum alınamadı, haritadan seçebilirsiniz');
  }
}

class KonumHatasi implements Exception {
  final String mesaj;
  const KonumHatasi(this.mesaj);
}

final konumDeposu = KonumDeposu();
