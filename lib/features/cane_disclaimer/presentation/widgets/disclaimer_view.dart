import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../cubit/disclaimer_cubit.dart';

class DisclaimerView extends StatefulWidget {
  const DisclaimerView({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  State<DisclaimerView> createState() => _DisclaimerViewState();
}

class _DisclaimerViewState extends State<DisclaimerView> {
  @override
  void initState() {
    super.initState();
    context.read<DisclaimerCubit>().announce();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.read<DisclaimerCubit>().texts;
    final theme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: AppDimens.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            texts.heading,
            style: theme.headlineMedium,
            textAlign: TextAlign.center,
          ).asHeader(),
          const SizedBox(height: AppDimens.itemGap),
          for (final point in texts.points) ...[
            Text(point, style: theme.bodyLarge),
            const SizedBox(height: AppDimens.itemGap),
          ],
          FilledButton(
            onPressed: widget.onAccept,
            child: Text(texts.acceptAction),
          ).asButton(label: texts.acceptAction, onTap: widget.onAccept),
          const SizedBox(height: AppDimens.itemGap),
          OutlinedButton(
            onPressed: widget.onDecline,
            child: Text(texts.declineAction),
          ).asButton(label: texts.declineAction, onTap: widget.onDecline),
        ],
      ),
    );
  }
}
