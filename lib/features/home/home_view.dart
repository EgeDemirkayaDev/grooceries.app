import 'package:flutter/material.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'teslimat adresi',
              style: TextStyle(fontSize: 20, color: Colors.grey),
            ),
            Text(
              'atina,Yunanistan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              //ileride spete gitme kodu
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // 1. Arama çubuğu
          const SearchBar(
            hintText: 'market veya ürün ara',
            leading: Icon(Icons.search),
            elevation: WidgetStatePropertyAll(1),
          ),
          const SizedBox(height: 25),

          // 2. Kategoriler baslıgı
          const Text(
            'Kategoriler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // 3. Kategori listesi
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryChip('atıştırmalık'),
                _buildCategoryChip('temizlik'),
                _buildCategoryChip('temel gıda'),
                _buildCategoryChip('içecekler'),
              ],
            ),
          ),
          const SizedBox(height: 25),

          // 4. Yakındaki marketler
          const Text(
            'yakındaki marketler',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // 5. Market kartı
          Card(
            elevation: 2,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.storefront,
                  size: 32,
                  color: Colors.cyan,
                ),
              ),
              title: const Text(
                'nikOS supermarket',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'Minimum sipariş 10euro teslimat 30dk kapanış 22:30',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                //ilerde marketin detayları
              },
            ),
          ), // İŞTE EKSİK OLAN PARANTEZ BURADAYDI!
        ],
      ),
    );
  }

  // Kategoriler için buton ureten fonks
  Widget _buildCategoryChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Chip(
        label: Text(label),
        backgroundColor: Colors.cyan.shade50,
        side: BorderSide(color: Colors.cyan.shade200),
      ),
    );
  }
}
