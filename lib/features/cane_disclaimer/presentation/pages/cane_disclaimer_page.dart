import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_destination.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../cubit/disclaimer_cubit.dart';
import '../widgets/disclaimer_view.dart';

/// Shown before any mobility feature and sends the user back after accept
class CaneDisclaimerPage extends StatelessWidget {
  const CaneDisclaimerPage({super.key, this.returnPath});

  final String? returnPath;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DisclaimerCubit>();
    final home = AppDestination.initial.path;

    Future<void> accept() async {
      await cubit.accept();
      if (!context.mounted) return;
      final next = returnPath ?? home;
      // the screen below stays so going back never closes the app
      context.canPop() ? context.pushReplacement(next) : context.go(next);
    }

    void decline() {
      cubit.decline();
      context.go(home);
    }

    return ScreenScaffold(
      title: cubit.texts.title,
      child: DisclaimerView(onAccept: accept, onDecline: decline),
    );
  }
}
