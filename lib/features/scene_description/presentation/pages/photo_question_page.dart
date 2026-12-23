import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../../camera/domain/entities/captured_image.dart';
import '../cubit/photo_question_cubit.dart';
import '../cubit/photo_question_state.dart';
import '../texts/photo_question_texts_lookup.dart';
import '../widgets/photo_question_view.dart';

/// One question at a time about the photo that was just described
class PhotoQuestionPage extends StatefulWidget {
  const PhotoQuestionPage({super.key, required this.image});

  final CapturedImage image;

  @override
  State<PhotoQuestionPage> createState() => _PhotoQuestionPageState();
}

class _PhotoQuestionPageState extends State<PhotoQuestionPage> {
  final TextEditingController _question = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PhotoQuestionCubit>().open(widget.image);
    });
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final texts = photoQuestionTextsFor(language);
    return ScreenScaffold(
      title: texts.title,
      child: Padding(
        padding: AppDimens.pagePadding,
        child: BlocBuilder<PhotoQuestionCubit, PhotoQuestionState>(
          builder: (context, state) => PhotoQuestionView(
            texts: texts,
            state: state,
            question: _question,
            languageCode: language,
          ),
        ),
      ),
    );
  }
}
