import 'package:equatable/equatable.dart';

class OcrBox extends Equatable {
  const OcrBox({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double left;
  final double top;
  final double width;
  final double height;

  @override
  List<Object> get props => [left, top, width, height];
}

class OcrBlock extends Equatable {
  const OcrBlock({
    required this.text,
    required this.language,
    required this.box,
    required this.order,
  });

  final String text;
  final String language;
  final OcrBox box;
  final int order;

  @override
  List<Object> get props => [text, language, box, order];
}

class OcrDocument extends Equatable {
  const OcrDocument({this.blocks = const []});

  final List<OcrBlock> blocks;

  bool get isEmpty => blocks.every((block) => block.text.trim().isEmpty);

  @override
  List<Object> get props => [blocks];
}
