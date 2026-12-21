import 'package:go_router/go_router.dart';

import '../../core/di/injected_cubit.dart';
import 'presentation/cubit/navigation_cubit.dart';
import 'presentation/pages/navigation_page.dart';

const String navigationPath = '/navigation';

GoRoute navigationRoute() => GoRoute(
  path: navigationPath,
  builder: (context, state) =>
      const InjectedCubit<NavigationCubit>(child: NavigationPage()),
);
