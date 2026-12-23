import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/accessibility/semantics_extension.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../../camera_capture/presentation/widgets/camera_action_button.dart';
import '../../contracts/reading_controller.dart';
import '../../contracts/reading_status.dart';
import '../../flow/ocr_flow.dart';
import '../texts/reading_page_texts_lookup.dart';
import '../widgets/reading_controls.dart';

class DocumentReadingPage extends StatefulWidget {
  const DocumentReadingPage({super.key});

  @override
  State<DocumentReadingPage> createState() => _DocumentReadingPageState();
}

class _DocumentReadingPageState extends State<DocumentReadingPage> {
  late final OcrFlow _flow;
  late final ReadingController _reading;
  StreamSubscription<ReadingStatus>? _statusSubscription;

  bool _starting = false;
  ReadingStatus _status = ReadingStatus.empty;

  @override
  void initState() {
    super.initState();
    _flow = sl<OcrFlow>();
    _reading = sl<ReadingController>();
    _status = _reading.status;
    _statusSubscription = _reading.statuses.listen(_onStatusChanged);
  }

  void _onStatusChanged(ReadingStatus status) {
    if (!mounted) return;
    setState(() => _status = status);
  }

  Future<void> _startReading() async {
    if (_starting || _flow.isRunning) return;

    setState(() => _starting = true);
    try {
      await _flow.start();
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = readingPageTextsFor(
      Localizations.localeOf(context).languageCode,
    );
    final theme = Theme.of(context);
    final hasReading =
        _status != ReadingStatus.empty && _status != ReadingStatus.ready;
    return ScreenScaffold(
      title: texts.title,
      child: Center(
        child: SingleChildScrollView(
          padding: AppDimens.pagePadding,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimens.readableWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.document_scanner_outlined,
                  size: AppDimens.buttonHeight,
                  color: theme.colorScheme.primary,
                ).decorative(),
                const SizedBox(height: AppDimens.itemGap),
                Text(
                  texts.heading,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppDimens.chipGap),
                Text(
                  texts.instructions,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimens.itemGap * 2),
                CameraActionButton(
                  label: _starting ? texts.opening : texts.openCamera,
                  onTap: _startReading,
                ),
                if (hasReading) ...[
                  const SizedBox(height: AppDimens.itemGap),
                  const Divider(),
                  const SizedBox(height: AppDimens.itemGap),
                  ReadingControls(
                    texts: texts,
                    status: _status,
                    reading: _reading,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
