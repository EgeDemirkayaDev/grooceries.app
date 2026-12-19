import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:grooceries/features/admin/admin_view.dart';
import 'package:grooceries/features/home/home_view.dart';
import 'package:grooceries/features/kurye/kurye_view.dart';
import 'package:grooceries/features/market/market_detail_view.dart';
import 'package:grooceries/features/sepet/sepet_view.dart';
import 'package:grooceries/features/siparis/siparis_takip_view.dart';
import 'package:grooceries/features/siparis/siparislerim_view.dart';

GoRouter routerOlustur() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeView()),
    GoRoute(
      path: '/market/:id',
      builder: (context, state) =>
          MarketDetailView(marketId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/sepet', builder: (context, state) => const SepetView()),
    GoRoute(
      path: '/siparisler',
      builder: (context, state) => const SiparislerimView(),
    ),
    GoRoute(
      path: '/siparis/:id',
      builder: (context, state) =>
          SiparisTakipView(siparisId: state.pathParameters['id']!),
    ),
    // Giriş sistemi gelene kadar bu iki panel sadece geliştirme modunda açık.
    // Böylece yayınlanan müşteri uygulamasında erişilemez.
    if (kDebugMode) ...[
      GoRoute(path: '/admin', builder: (context, state) => const AdminView()),
      GoRoute(path: '/kurye', builder: (context, state) => const KuryeView()),
    ],
  ],
);

final goRouter = routerOlustur();
