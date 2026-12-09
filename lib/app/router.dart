import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';
import 'route_not_found_screen.dart';

part 'router.g.dart';

abstract final class AppRoutes {
  static const String notices = '/';
}

/// The brief asks for a single screen (notices open in place, with no detail
/// route). go_router is still used, so deep links can be added later
/// without restructuring.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.notices,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        builder: (_, _) => const NoticesScreen(),
      ),
    ],
    errorBuilder: (_, _) => const RouteNotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
}
