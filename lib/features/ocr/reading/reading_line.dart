import 'package:equatable/equatable.dart';

class ReadingLine extends Equatable {
  const ReadingLine({required this.text, required this.languageCode});

  final String text;
  final String languageCode;

  @override
  List<Object> get props => [text, languageCode];
}
