import 'package:go_router/go_router.dart';
import 'package:grooceries/features/home/home_view.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [GoRoute(path: '/', builder: (context, state) => const HomeView())],
);
