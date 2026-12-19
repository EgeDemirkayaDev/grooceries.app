import 'package:go_router/go_router.dart';
import 'package:grooceries/features/home/home_view.dart';
import 'package:grooceries/features/konum/konum_sec_view.dart';
import 'package:grooceries/features/market/market_detail_view.dart';
import 'package:grooceries/features/oturum/giris_view.dart';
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
    GoRoute(path: '/konum', builder: (context, state) => const KonumSecView()),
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
    GoRoute(
      path: '/giris',
      builder: (context, state) =>
          GirisView(kayitAcik: true, girisSonrasi: () => context.pop()),
    ),
  ],
);

final goRouter = routerOlustur();
