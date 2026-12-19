//SAHTE VERİTABANIMIZ

import 'package:flutter/material.dart';
import 'package:grooceries/core/models/market.model.dart';

final List<Market> sahteVeritabani = [
  // 1. KAYIT: NİKOS SUPERMARKET
  Market(
    id: 'm1',
    ad: 'Nikos Supermarket',
    adres: 'İskeçe Merkez',
    urunler: [
      Urun(
        id: 'u1',
        ad: 'Taze Kırmızı Elma (1 kg)',
        fiyat: 2.50,
        ikon: Icons.apple,
      ),
      Urun(
        id: 'u2',
        ad: 'Günlük Süt (1 L)',
        fiyat: 1.20,
        ikon: Icons.local_drink,
      ),
      Urun(
        id: 'u3',
        ad: 'Tam Buğday Ekmeği',
        fiyat: 0.90,
        ikon: Icons.bakery_dining,
      ),
    ],
  ),

  // 2. KAYIT: EGE BAKKALİYESİ
  Market(
    id: 'm2',
    ad: 'Ege Bakkaliyesi',
    adres: 'Eski Şehir, İskeçe',
    urunler: [
      Urun(
        id: 'u4',
        ad: 'Soğuk Kola (330ml)',
        fiyat: 1.50,
        ikon: Icons.local_cafe,
      ),
      Urun(id: 'u5', ad: 'Baharatlı Cips', fiyat: 2.00, ikon: Icons.fastfood),
      Urun(id: 'u6', ad: 'Sütlü Çikolata', fiyat: 1.00, ikon: Icons.cake),
    ],
  ),
];
