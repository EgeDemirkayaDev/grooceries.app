// Testlerin kullandığı örnek marketler.

import 'package:latlong2/latlong.dart';
import 'package:grooceries/core/models/market.model.dart';

final List<Market> ornekMarketler = [
  // 1. KAYIT: NİKOS SUPERMARKET
  Market(
    id: 'm1',
    ad: 'Nikos Supermarket',
    adres: 'İskeçe Merkez',
    konum: const LatLng(41.1349, 24.8880), // yaklaşık, örnek
    urunler: [
      Urun(id: 'u1', ad: 'Taze Kırmızı Elma (1 kg)', fiyat: 2.50),
      Urun(id: 'u2', ad: 'Günlük Süt (1 L)', fiyat: 1.20),
      Urun(id: 'u3', ad: 'Tam Buğday Ekmeği', fiyat: 0.90),
    ],
  ),

  // 2. KAYIT: EGE BAKKALİYESİ
  Market(
    id: 'm2',
    ad: 'Ege Bakkaliyesi',
    adres: 'Eski Şehir, İskeçe',
    konum: const LatLng(41.1415, 24.8875), // yaklaşık, örnek
    urunler: [
      Urun(id: 'u4', ad: 'Soğuk Kola (330ml)', fiyat: 1.50),
      Urun(id: 'u5', ad: 'Baharatlı Cips', fiyat: 2.00),
      Urun(id: 'u6', ad: 'Sütlü Çikolata', fiyat: 1.00),
    ],
  ),
];
