import 'package:equatable/equatable.dart';

import '../../../../core/utils/json_fields.dart';
import '../../data/remote/navigation_constants.dart';

class NavigationDestination extends Equatable {
  const NavigationDestination({required this.id, required this.name});

  factory NavigationDestination.fromJson(Map<String, dynamic> json) =>
      NavigationDestination(
        id: requiredField<String>(json, NavigationConstants.idKey),
        name: requiredField<String>(json, NavigationConstants.nameKey),
      );

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
