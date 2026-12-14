import 'package:flutter/material.dart' hide NavigationDestination;

import '../../../core/accessibility/semantics_extension.dart';
import '../../../core/constants/app_dimens.dart';
import '../../navigation/domain/entities/navigation_destination.dart';
import '../../navigation/flow/navigation_state.dart';
import '../../navigation/presentation/cubit/navigation_cubit.dart';
import 'texts/navigation_lab_texts.dart';

/// Destination picker list with toggle selection and clipped rounded cards
class NavigationLabDestinations extends StatelessWidget {
  const NavigationLabDestinations({
    required this.state,
    required this.cubit,
    required this.texts,
    super.key,
  });

  final NavigationState state;
  final NavigationCubit cubit;
  final NavigationLabTexts texts;

  @override
  Widget build(BuildContext context) {
    final destinations = _destinationsOf(state);
    if (destinations.isEmpty) return const SizedBox.shrink();
    final selectedId = _selectedId(state);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texts.destinationsHeader).asHeader(),
        const SizedBox(height: AppDimens.itemGap),
        for (final item in destinations)
          _tile(item, isSelected: item.id == selectedId, colors: colors),
      ],
    );
  }

  Widget _tile(
    NavigationDestination item, {
    required bool isSelected,
    required ColorScheme colors,
  }) => Card(
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    color: isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
      side: BorderSide(
        color: isSelected ? colors.primary : colors.outlineVariant,
      ),
    ),
    child:
        ListTile(
          selected: isSelected,
          title: Text(item.name),
          trailing: Icon(
            isSelected ? Icons.check_circle : Icons.chevron_right,
            color: isSelected ? colors.primary : null,
          ),
          onTap: () => _onTap(item, isSelected: isSelected),
        ).asButton(
          label: item.name,
          onTap: () => _onTap(item, isSelected: isSelected),
        ),
  );

  void _onTap(NavigationDestination item, {required bool isSelected}) {
    if (isSelected) return cubit.back();
    if (state is NavigationAwaitingStart) cubit.back();
    cubit.chooseDestination(item);
  }

  List<NavigationDestination> _destinationsOf(NavigationState current) =>
      switch (current) {
        NavigationSelecting(:final destinations) => destinations,
        NavigationAwaitingStart(:final destinations) => destinations,
        NavigationFailed(:final destinations) => destinations,
        NavigationIdle() ||
        NavigationLoadingDestinations() ||
        NavigationLoadingRoute() ||
        NavigationGuiding() ||
        NavigationArrived() => const [],
      };

  String? _selectedId(NavigationState current) => switch (current) {
    NavigationAwaitingStart(:final destination) => destination.id,
    NavigationLoadingRoute(:final destination) => destination.id,
    NavigationFailed(:final destination) => destination?.id,
    NavigationIdle() ||
    NavigationLoadingDestinations() ||
    NavigationSelecting() ||
    NavigationGuiding() ||
    NavigationArrived() => null,
  };
}
