import 'package:equatable/equatable.dart';

import '../../../../core/consent/consent.dart';

class ConsentRecord extends Equatable {
  const ConsentRecord({
    this.granted = const {},
    this.answered,
    this.policyVersion,
  });

  final Set<ConsentScope> granted;

  /// The questions the user saw, null in a record from before this was saved
  final Set<ConsentScope>? answered;
  final String? policyVersion;

  bool get isCurrent => policyVersion == ConsentPolicy.version;

  bool allows(ConsentScope scope) => granted.contains(scope);

  /// A question that is added later must still be asked
  bool hasAnswer(ConsentScope scope) =>
      isCurrent && (answered?.contains(scope) ?? true);

  /// Drops answers to questions that are not asked now
  ConsentRecord only(Set<ConsentScope> asked) => ConsentRecord(
    granted: granted.intersection(asked),
    answered: isCurrent ? asked.where(hasAnswer).toSet() : answered,
    policyVersion: policyVersion,
  );

  ConsentRecord withDecision(
    ConsentScope scope, {
    required bool allowed,
    required bool complete,
  }) {
    final next = Set<ConsentScope>.of(granted);
    allowed ? next.add(scope) : next.remove(scope);
    return ConsentRecord(
      granted: Set.unmodifiable(next),
      answered: Set.unmodifiable({...?answered, scope}),
      policyVersion: complete || isCurrent
          ? ConsentPolicy.version
          : policyVersion,
    );
  }

  @override
  List<Object?> get props => [granted, answered, policyVersion];
}
