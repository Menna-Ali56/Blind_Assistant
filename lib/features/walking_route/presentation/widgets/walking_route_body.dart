import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/errors/messages/error_message_mapper.dart';
import '../../../../core/widgets/screen_with_actions.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../flow/walk_tracker.dart';
import '../texts/walking_route_texts.dart';
import '../walking_route_cubit.dart';
import '../walking_route_state.dart';

/// The voice speaks each change so nothing here is a live region
class WalkingRouteBody extends StatelessWidget {
  const WalkingRouteBody({
    super.key,
    required this.texts,
    required this.state,
    required this.place,
    required this.languageCode,
  });

  final WalkingRouteTexts texts;
  final WalkingRouteState state;
  final TextEditingController place;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WalkingRouteCubit>();
    final saved = state.saved;
    final stop = _button(texts.stopAction, cubit.cancel, primary: false);
    return switch (state.stage) {
      WalkStage.notReady => _view(context, _problem()),
      WalkStage.asking => _view(
        context,
        texts.askPlace,
        field: _field(cubit),
        actions: [_button(texts.searchAction, () => cubit.search(place.text))],
      ),
      WalkStage.searching || WalkStage.planning => _view(
        context,
        texts.working,
        busy: true,
        actions: [stop],
      ),
      WalkStage.choosing => _view(
        context,
        state.places.isEmpty ? texts.noPlaces : texts.choosePlace,
        actions: [
          for (final item in state.places)
            _button(item.name, () => cubit.choose(item)),
          _button(texts.newAction, cubit.cancel, primary: false),
        ],
      ),
      WalkStage.guiding => _guiding(context, cubit, stop),
      WalkStage.arrived => _view(
        context,
        texts.arrivedAt(state.route!),
        actions: [_button(texts.newAction, cubit.cancel)],
      ),
      WalkStage.failed => _view(
        context,
        _problem(),
        actions: [
          if (saved != null)
            _button(texts.savedAction(saved), cubit.useSaved)
          else
            _button(texts.retryAction, cubit.retry),
          _button(texts.newAction, cubit.cancel, primary: false),
        ],
      ),
    };
  }

  Widget _guiding(BuildContext context, WalkingRouteCubit cubit, Widget stop) {
    final step = state.route!.steps[state.stepIndex];
    final left = state.metersLeft;
    if (state.trouble != WalkTrouble.none) {
      return _view(
        context,
        texts.troubleText(state.trouble),
        actions: [_button(texts.replanAction, cubit.replan), stop],
      );
    }
    return _view(
      context,
      texts.step(step),
      detail: left == null ? null : texts.left(left),
      actions: [
        _button(texts.repeatAction, cubit.repeatStep),
        _button(texts.nextAction, cubit.tellNext, primary: false),
        stop,
      ],
    );
  }

  String _problem() => const ErrorMessageMapper().map(
    state.failure!,
    languageCode: languageCode,
  );

  Widget _field(WalkingRouteCubit cubit) => Semantics(
    label: texts.placeField,
    child: TextField(
      controller: place,
      textInputAction: TextInputAction.search,
      onSubmitted: cubit.search,
      decoration: InputDecoration(
        hintText: texts.placeField,
        hintMaxLines: AppDimens.hintLines,
      ),
    ),
  );

  Widget _view(
    BuildContext context,
    String message, {
    String? detail,
    Widget? field,
    bool busy = false,
    List<Widget> actions = const [],
  }) {
    final styles = Theme.of(context).textTheme;
    const gap = SizedBox(height: AppDimens.itemGap);
    return ScreenWithActions(
      content: Column(
        children: [
          if (busy) ...[const CircularProgressIndicator().decorative(), gap],
          Text(message, textAlign: TextAlign.center, style: styles.titleLarge),
          if (detail != null) ...[gap, Text(detail, style: styles.titleMedium)],
          if (field != null) ...[gap, field],
        ],
      ),
      actions: actions,
    );
  }

  Widget _button(String label, VoidCallback onTap, {bool primary = true}) =>
      CameraActionButton(label: label, onTap: onTap, primary: primary);
}
