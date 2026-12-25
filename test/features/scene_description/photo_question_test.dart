import 'dart:async';

import 'package:baseer/core/errors/failures/network_failure.dart';
import 'package:baseer/core/errors/result/result.dart';
import 'package:baseer/core/errors/supervisors/error_supervisor.dart';
import 'package:baseer/core/inference/photo_answer.dart';
import 'package:baseer/core/output/output.dart';
import 'package:baseer/core/tasks/task_cancel_token.dart';
import 'package:baseer/features/camera/domain/entities/captured_image.dart';
import 'package:baseer/features/scene_description/contracts/photo_questions.dart';
import 'package:baseer/features/scene_description/data/waiting_photo_questions.dart';
import 'package:baseer/features/scene_description/presentation/cubit/photo_question_cubit.dart';
import 'package:baseer/features/scene_description/presentation/pages/photo_question_page.dart';
import 'package:baseer/features/scene_description/presentation/photo_question_voice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/screen_checks.dart';
import '../currency/currency_flow_harness.dart';

class _Service implements PhotoQuestions {
  Completer<Result<PhotoAnswer>> next = Completer();
  final List<String> asked = [];
  TaskCancelToken? token;

  @override
  bool get isReady => true;

  @override
  Future<Result<PhotoAnswer>> ask(
    CapturedImage image,
    String question, {
    TaskCancelToken? cancel,
  }) {
    asked.add(question);
    token = cancel;
    return next.future;
  }
}

void main() {
  late RecordingChannel channel;
  late List<String> failures;

  Future<void> show(WidgetTester tester, PhotoQuestions service) async {
    channel = RecordingChannel();
    failures = [];
    final supervisor = ErrorSupervisor();
    supervisor.reports.listen((report) => failures.add(report.failure.code));
    final cubit = PhotoQuestionCubit(
      questions: service,
      voice: PhotoQuestionVoice(
        output: OutputCoordinator(channel),
        languageCode: () => 'en',
      ),
      supervisor: supervisor,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: PhotoQuestionPage(image: photo),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> ask(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text('Ask'));
    await tester.pump();
  }

  testWidgets('says it is not available before anything is typed', (
    tester,
  ) async {
    await show(tester, const WaitingPhotoQuestions());

    expect(find.text('This feature is not available yet.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(channel.spoken, ['This feature is not available yet.']);
    expect(failures, isEmpty);
  });

  testWidgets('nothing is cut on a small phone with large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final service = _Service();
    await show(tester, service);
    expect(cutTexts(tester), isEmpty);
    await ask(tester, 'What colour is the door?');
    expect(cutTexts(tester), isEmpty);
    service.next.complete(
      const ResultSuccess(PhotoAnswer(answer: 'A blue door', confidence: 1)),
    );
    await tester.pump();
    expect(cutTexts(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('waits, answers and repeats the answer', (tester) async {
    final service = _Service();
    await show(tester, service);
    await ask(tester, ' What colour is the door? ');

    expect(service.asked, ['What colour is the door?']);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.next.complete(
      const ResultSuccess(PhotoAnswer(answer: 'It is blue.', confidence: 0.9)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('It is blue.'), findsOneWidget);
    await tester.tap(find.text('Repeat the answer'));
    await tester.pump();
    expect(channel.spoken.where((s) => s == 'It is blue.'), hasLength(2));
  });

  testWidgets('a weak answer says it is not sure', (tester) async {
    final service = _Service();
    await show(tester, service);
    await ask(tester, 'Is it open?');
    service.next.complete(
      const ResultSuccess(PhotoAnswer(answer: 'Yes.', confidence: 0.2)),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('I am not sure. Yes.'), findsOneWidget);
  });

  testWidgets('no internet keeps the question so it can be sent again', (
    tester,
  ) async {
    final service = _Service();
    await show(tester, service);
    await ask(tester, 'Is it open?');
    service.next.complete(const ResultFailure(NetworkFailure()));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('No internet connection'), findsOneWidget);
    expect(find.text('Is it open?'), findsOneWidget);
    service.next = Completer();
    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(service.asked, hasLength(2));
  });

  testWidgets('cancel stops the request and drops a late answer', (
    tester,
  ) async {
    final service = _Service();
    await show(tester, service);
    await ask(tester, 'Is it open?');
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    service.next.complete(
      const ResultSuccess(PhotoAnswer(answer: 'Late.', confidence: 0.9)),
    );
    await tester.pump();

    expect(service.token!.isCancelled, isTrue);
    expect(find.text('Late.'), findsNothing);
  });

  testWidgets('an empty question is never sent', (tester) async {
    final service = _Service();
    await show(tester, service);
    await ask(tester, '   ');

    expect(service.asked, isEmpty);
    expect(channel.spoken, contains('Type the question first.'));
  });
}
