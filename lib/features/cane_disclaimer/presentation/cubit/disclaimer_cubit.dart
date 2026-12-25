import '../../../../core/accessibility/screen_reader_status.dart';
import '../../../../core/cubit/base_cubit.dart';
import '../../../../core/errors/handlers/error_logger.dart';
import '../../../../core/output/output.dart';
import '../../data/disclaimer_settings.dart';
import '../../domain/entities/disclaimer_record.dart';
import '../../domain/repositories/disclaimer_repository.dart';
import '../../domain/repositories/mobility_gate.dart';
import '../texts/disclaimer_texts.dart';
import '../texts/disclaimer_texts_lookup.dart';
import 'disclaimer_state.dart';

class DisclaimerCubit extends BaseCubit<DisclaimerState>
    implements MobilityGate {
  DisclaimerCubit({
    required this.repository,
    required this.output,
    required this.languageCode,
    this.screenReader = const PlatformScreenReaderStatus(),
    this.logger = const ErrorLogger(),
    this.version = DisclaimerSettings.version,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const DisclaimerState());

  final DisclaimerRepository repository;
  final OutputCoordinator output;
  final String Function() languageCode;
  final ScreenReaderStatus screenReader;
  final ErrorLogger logger;
  final int version;
  final DateTime Function() _now;

  DisclaimerTexts get texts => disclaimerTextsFor(languageCode());

  @override
  bool get isOpen => state.accepted;

  @override
  Future<bool> check() async {
    if (!state.loaded) await load();
    return state.accepted;
  }

  Future<void> load() async {
    var record = const DisclaimerRecord();
    final result = await repository.load();
    result.fold(onSuccess: (loaded) => record = loaded, onFailure: _log);
    safeEmit(
      DisclaimerState(loaded: true, accepted: record.acceptedFor(version)),
    );
  }

  /// Opens the gate for this session even when saving fails
  Future<void> accept() async {
    final record = DisclaimerRecord(version: version, acceptedAt: _now());
    safeEmit(const DisclaimerState(loaded: true, accepted: true));
    final result = await repository.save(record);
    result.fold(onSuccess: (_) {}, onFailure: _log);
    _say(texts.acceptedMessage);
  }

  void decline() => _say(texts.declinedMessage);

  void announce() {
    if (!screenReader.isActive) _say(texts.announcement);
  }

  Future<void> reset() async {
    safeEmit(const DisclaimerState(loaded: true));
    final result = await repository.clear();
    result.fold(onSuccess: (_) {}, onFailure: _log);
  }

  void _log(Object failure) => logger.log(
    failure,
    StackTrace.current,
    context: DisclaimerSettings.logContext,
  );

  void _say(String text) => output.submit(
    OutputMessage(
      text: text,
      languageCode: languageCode(),
      priority: OutputPriority.reply,
      key: DisclaimerSettings.ownerId,
      ownerId: DisclaimerSettings.ownerId,
    ),
  );
}
