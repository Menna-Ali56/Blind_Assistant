import 'package:equatable/equatable.dart';

import '../../../../core/consent/consent_scope.dart';
import '../../domain/entities/consent_record.dart';

class ConsentState extends Equatable {
  const ConsentState({
    this.record = const ConsentRecord(),
    this.decided = const {},
    this.loaded = false,
    this.asked = const {ConsentScope.imageUpload},
  });

  final ConsentRecord record;
  final Set<ConsentScope> decided;
  final bool loaded;

  /// The questions this version of the app asks
  final Set<ConsentScope> asked;

  bool allows(ConsentScope scope) => record.allows(scope);

  ConsentScope? get pending => asked
      .where((scope) => !decided.contains(scope) && !record.hasAnswer(scope))
      .firstOrNull;

  bool get isComplete => loaded && pending == null;

  ConsentState copyWith({
    ConsentRecord? record,
    Set<ConsentScope>? decided,
    bool? loaded,
  }) {
    return ConsentState(
      record: record ?? this.record,
      decided: decided ?? this.decided,
      loaded: loaded ?? this.loaded,
      asked: asked,
    );
  }

  @override
  List<Object?> get props => [record, decided, loaded, asked];
}
