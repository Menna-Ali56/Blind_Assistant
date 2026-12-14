import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/widgets/screen_scaffold.dart';
import '../../navigation/presentation/cubit/navigation_cubit.dart';
import 'navigation_lab_body.dart';
import 'texts/navigation_lab_texts_lookup.dart';

/// Developer lab screen for testing indoor navigation flow
class NavigationLabPage extends StatelessWidget {
  const NavigationLabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final texts = navigationLabTextsFor(languageCode);
    return BlocProvider<NavigationCubit>(
      create: (_) => sl<NavigationCubit>(),
      child: ScreenScaffold(
        title: texts.title,
        child: NavigationLabBody(texts: texts),
      ),
    );
  }
}
