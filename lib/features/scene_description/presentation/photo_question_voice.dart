import '../../../core/errors/failures/failure.dart';
import '../../../core/errors/messages/error_message_mapper.dart';
import '../../../core/inference/photo_answer.dart';
import '../../../core/output/output.dart';
import 'texts/photo_question_texts.dart';
import 'texts/photo_question_texts_lookup.dart';

class PhotoQuestionVoice {
  PhotoQuestionVoice({required this._output, required this._languageCode});

  static const String ownerId = 'photo_question';

  final OutputCoordinator _output;
  final String Function() _languageCode;

  PhotoQuestionTexts get _texts => photoQuestionTextsFor(_languageCode());

  void needsQuestion() => _say(_texts.needsQuestion);

  /// Spoken on every visit, the error speech stays silent for repeats
  void failure(Failure failure) => _say(
    const ErrorMessageMapper().map(failure, languageCode: _languageCode()),
  );

  void asking() => _say(_texts.asking);

  void answer(PhotoAnswer answer) => _say(_texts.spoken(answer));

  void stop() => _output.cancelOwner(ownerId);

  void _say(String text) => _output.submit(
    OutputMessage(
      text: text,
      languageCode: _languageCode(),
      priority: OutputPriority.reply,
      key: ownerId,
      ownerId: ownerId,
    ),
  );
}
