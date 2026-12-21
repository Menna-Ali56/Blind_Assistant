import 'package:flutter/material.dart' hide NavigationDestination;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/errors/messages/error_message_mapper.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../data/repositories/connection_failure.dart';
import '../../domain/entities/navigation_destination.dart';
import '../../flow/navigation_failure_stage.dart';
import '../../flow/navigation_phrase.dart';
import '../../flow/navigation_state.dart';
import '../../texts/navigation_flow_texts_lookup.dart';
import '../cubit/navigation_cubit.dart';
import '../texts/navigation_page_texts.dart';

/// Shows the state of the navigation flow with large, labelled buttons
class NavigationBody extends StatelessWidget {
  const NavigationBody({
    required this.texts,
    required this.languageCode,
    required this.onScan,
    super.key,
  });

  static const ErrorMessageMapper _errors = ErrorMessageMapper();

  final NavigationPageTexts texts;
  final String languageCode;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NavigationCubit>();
    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, state) => ListView(
        padding: AppDimens.pagePadding,
        children: [
          _message(context, _textFor(state)).asLiveRegion(),
          const SizedBox(height: AppDimens.itemGap),
          ..._actions(cubit, state),
          ..._destinations(cubit, state),
        ],
      ),
    );
  }

  Widget _message(BuildContext context, String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.titleLarge,
  );

  String _textFor(NavigationState state) => switch (state) {
    NavigationIdle() => texts.idleMessage,
    NavigationLoadingDestinations() ||
    NavigationLoadingRoute() => texts.loadingMessage,
    NavigationSelecting() => texts.chooseMessage,
    NavigationAwaitingStart() => texts.scanMessage,
    NavigationGuiding(:final outcome, :final stepIndex) => texts.step(
      stepIndex + 1,
      outcome.route.voiceInstructions.length,
      outcome.route.voiceInstructions[stepIndex],
    ),
    NavigationArrived(:final route) => texts.arrived(route.targetDestination),
    NavigationFailed(:final failure) =>
      isConnectionFailure(failure)
          ? navigationFlowTextsFor(
                  languageCode,
                ).phrases[NavigationPhrase.noSavedRoute] ??
                ''
          : _errors.map(failure, languageCode: languageCode),
  };

  List<Widget> _actions(NavigationCubit cubit, NavigationState state) {
    final buttons = switch (state) {
      NavigationIdle() ||
      NavigationArrived() => [_button(texts.startAction, cubit.start)],
      NavigationAwaitingStart() => [
        _button(texts.scanAction, onScan),
        _button(texts.changeAction, cubit.back, primary: false),
        _button(texts.cancelAction, cubit.cancel, primary: false),
      ],
      NavigationGuiding() => [
        _button(texts.nextAction, cubit.next),
        _button(texts.repeatAction, cubit.repeat, primary: false),
        _button(texts.previousAction, cubit.previous, primary: false),
        _button(texts.cancelAction, cubit.cancel, primary: false),
      ],
      NavigationFailed(:final stage) => [
        _button(texts.retryAction, cubit.retry),
        if (stage != NavigationFailureStage.destinations)
          _button(texts.cancelAction, cubit.cancel, primary: false),
      ],
      NavigationSelecting() => [
        _button(texts.cancelAction, cubit.cancel, primary: false),
      ],
      NavigationLoadingDestinations() || NavigationLoadingRoute() => [
        _button(texts.cancelAction, cubit.cancel, primary: false),
      ],
    };
    return [
      for (final button in buttons) ...[
        button,
        const SizedBox(height: AppDimens.itemGap),
      ],
    ];
  }

  Widget _button(String label, VoidCallback onTap, {bool primary = true}) =>
      CameraActionButton(label: label, onTap: onTap, primary: primary);

  List<Widget> _destinations(NavigationCubit cubit, NavigationState state) {
    final items = switch (state) {
      NavigationSelecting(:final destinations) => destinations,
      _ => const <NavigationDestination>[],
    };
    return [
      for (final item in items) ...[
        _button(item.name, () => cubit.chooseDestination(item), primary: false),
        const SizedBox(height: AppDimens.itemGap),
      ],
    ];
  }
}
