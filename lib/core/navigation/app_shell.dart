import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_dimens.dart';
import '../widgets/word_fit.dart';
import 'app_destination.dart';
import 'texts/destination_texts_lookup.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(int index) {
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  /// One size for all the names so the longest one stays on one line
  TextScaler _nameScale(BuildContext context, List<String> names) {
    final screen = MediaQuery.of(context);
    final room = screen.size.width - screen.padding.horizontal;
    final style = Theme.of(context).textTheme.labelSmall;
    final scales = [
      for (final name in names)
        wordFitScaler(
          context,
          text: name,
          style: style,
          width: room / names.length - AppDimens.navNameGap,
          maxScale: AppDimens.navMaxScale,
        ),
    ];
    return scales.reduce((a, b) => a.scale(1) < b.scale(1) ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final names = [
      for (final item in AppDestination.values)
        destinationTextFor(item, language).label,
    ];
    // back leaves the app from the first tab only
    final isFirst = shell.currentIndex == AppDestination.initial.index;
    return PopScope<void>(
      canPop: isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(AppDestination.initial.index);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: _nameScale(context, names)),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _select,
            destinations: [
              for (final item in AppDestination.values)
                NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: names[item.index],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
