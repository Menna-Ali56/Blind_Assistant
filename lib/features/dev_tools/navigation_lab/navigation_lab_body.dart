import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_dimens.dart';
import '../../../core/errors/messages/error_message_mapper.dart';
import '../../navigation/data/repositories/connection_failure.dart';
import '../../navigation/flow/navigation_phrase.dart';
import '../../navigation/flow/navigation_state.dart';
import '../../navigation/presentation/cubit/navigation_cubit.dart';
import '../../navigation/texts/navigation_flow_texts_lookup.dart';
import 'navigation_lab_controls.dart';
import 'navigation_lab_destinations.dart';
import 'navigation_lab_qr_input.dart';
import 'texts/navigation_lab_texts.dart';

/// Interactive body for testing indoor navigation states and offline cache
class NavigationLabBody extends StatefulWidget {
  const NavigationLabBody({required this.texts, super.key});

  final NavigationLabTexts texts;

  @override
  State<NavigationLabBody> createState() => _NavigationLabBodyState();
}

class _NavigationLabBodyState extends State<NavigationLabBody> {
  static const ErrorMessageMapper _errors = ErrorMessageMapper();
  final TextEditingController _qrController = TextEditingController();

  @override
  void dispose() {
    _qrController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NavigationCubit>();
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, state) => ListView(
        padding: AppDimens.pagePadding,
        children: [
          Text('${widget.texts.statePrefix}${state.runtimeType}'),
          const SizedBox(height: AppDimens.itemGap),
          Text('${widget.texts.stepPrefix}${_stepText(state, languageCode)}'),
          const SizedBox(height: AppDimens.itemGap),
          NavigationLabControls(cubit: cubit, texts: widget.texts),
          const SizedBox(height: AppDimens.itemGap),
          NavigationLabQrInput(
            controller: _qrController,
            texts: widget.texts,
            onSubmit: _submitQr,
          ),
          const SizedBox(height: AppDimens.itemGap),
          NavigationLabDestinations(
            state: state,
            cubit: cubit,
            texts: widget.texts,
          ),
        ],
      ),
    );
  }

  void _submitQr(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    context.read<NavigationCubit>().startPointFound(trimmed);
  }

  String _stepText(NavigationState state, String languageCode) =>
      switch (state) {
        NavigationGuiding(:final outcome, :final stepIndex) =>
          outcome.route.voiceInstructions[stepIndex],
        NavigationArrived(:final route) => route.targetDestination,
        NavigationFailed(:final failure) =>
          isConnectionFailure(failure)
              ? navigationFlowTextsFor(
                      languageCode,
                    ).phrases[NavigationPhrase.noSavedRoute] ??
                    ''
              : _errors.map(failure, languageCode: languageCode),
        NavigationIdle() ||
        NavigationLoadingDestinations() ||
        NavigationSelecting() ||
        NavigationAwaitingStart() ||
        NavigationLoadingRoute() => '',
      };
}
