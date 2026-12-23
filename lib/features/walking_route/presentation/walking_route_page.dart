import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/di/injector.dart';
import '../../../core/safety/screen_awake.dart';
import '../../../core/widgets/screen_scaffold.dart';
import '../../navigation/contracts/active_navigation.dart';
import 'texts/walking_route_texts_lookup.dart';
import 'walking_route_controller.dart';
import 'walking_route_cubit.dart';
import 'walking_route_state.dart';
import 'widgets/walking_route_body.dart';

class WalkingRoutePage extends StatefulWidget {
  const WalkingRoutePage({super.key});

  @override
  State<WalkingRoutePage> createState() => _WalkingRoutePageState();
}

class _WalkingRoutePageState extends State<WalkingRoutePage> {
  final TextEditingController _place = TextEditingController();
  late final ActiveNavigation _active = sl<ActiveNavigation>();
  late final WalkingRouteController _controller;
  final ScreenAwake _screen = sl<ScreenAwake>();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<WalkingRouteCubit>();
    _active.attach(_controller = WalkingRouteController(cubit));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) cubit.open();
    });
    // a dark screen stops the position and the steps with it
    unawaited(_screen.keepOn(on: true));
  }

  @override
  void dispose() {
    unawaited(_screen.keepOn(on: false));
    _active.detach(_controller);
    _place.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final texts = walkingRouteTextsFor(language);
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: BlocBuilder<WalkingRouteCubit, WalkingRouteState>(
          builder: (context, state) => WalkingRouteBody(
            texts: texts,
            state: state,
            place: _place,
            languageCode: language,
          ),
        ),
      ),
    );
  }
}
