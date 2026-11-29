import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/di/injector.dart';
import '../../contracts/reading_controller.dart';
import '../../contracts/reading_status.dart';
import '../../flow/ocr_flow.dart';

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

  Future<void> _pause() => _reading.pause();

  Future<void> _resume() => _reading.resume();

  Future<void> _repeat() => _reading.repeat();

  Future<void> _nextLine() => _reading.nextLine();

  Future<void> _cancel() async {
    await _reading.cancel();
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isReading = _status == ReadingStatus.reading;
    final isPaused = _status == ReadingStatus.paused;
    final hasActiveReading = isReading || isPaused;
    final hasReadingResult =
        hasActiveReading || _status == ReadingStatus.finished;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'قراءة المستندات' : 'Document Reading'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppDimens.pagePadding,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.document_scanner_outlined,
                    size: theme.iconTheme.size == null
                        ? null
                        : theme.iconTheme.size! * 3,
                    color: colors.primary,
                  ),
                  const SizedBox(height: AppDimens.itemGap),
                  Text(
                    isArabic ? 'اقرأ النص من صورة' : 'Read text from a photo',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppDimens.itemGap / 2),
                  Text(
                    isArabic
                        ? 'وجّه الكاميرا نحو المستند والتقط صورة واضحة لبدء قراءة النص.'
                        : 'Point the camera at a document and capture a clear photo to start reading.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppDimens.itemGap * 2),
                  FilledButton.icon(
                    onPressed: _starting ? null : _startReading,
                    icon: _starting
                        ? SizedBox.square(
                            dimension: AppDimens.minTouch / 3,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      _starting
                          ? (isArabic ? 'جاري الفتح...' : 'Opening...')
                          : (isArabic ? 'افتح الكاميرا' : 'Open camera'),
                    ),
                  ),
                  if (hasReadingResult) ...[
                    const SizedBox(height: AppDimens.itemGap * 2),
                    Divider(color: colors.outlineVariant),
                    const SizedBox(height: AppDimens.itemGap),
                    Text(
                      _readingStatusLabel(_status, isArabic),
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium?.copyWith(
                        color: isPaused ? colors.tertiary : colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppDimens.itemGap),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppDimens.itemGap / 2,
                      runSpacing: AppDimens.itemGap / 2,
                      children: [
                        if (isReading)
                          OutlinedButton.icon(
                            onPressed: _pause,
                            icon: const Icon(Icons.pause),
                            label: Text(isArabic ? 'إيقاف مؤقت' : 'Pause'),
                          ),
                        if (isPaused)
                          FilledButton.icon(
                            onPressed: _resume,
                            icon: const Icon(Icons.play_arrow),
                            label: Text(isArabic ? 'استكمال' : 'Resume'),
                          ),
                        OutlinedButton.icon(
                          onPressed:
                              hasActiveReading ||
                                  _status == ReadingStatus.finished
                              ? _repeat
                              : null,
                          icon: const Icon(Icons.repeat),
                          label: Text(isArabic ? 'إعادة' : 'Repeat'),
                        ),
                        OutlinedButton.icon(
                          onPressed: hasActiveReading ? _nextLine : null,
                          icon: const Icon(Icons.skip_next),
                          label: Text(isArabic ? 'السطر التالي' : 'Next line'),
                        ),
                        TextButton.icon(
                          onPressed: _cancel,
                          icon: Icon(Icons.stop, color: colors.error),
                          label: Text(
                            isArabic ? 'إلغاء القراءة' : 'Cancel reading',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _readingStatusLabel(ReadingStatus status, bool isArabic) {
    return switch (status) {
      ReadingStatus.empty =>
        isArabic ? 'لا يوجد نص للقراءة' : 'No text to read',
      ReadingStatus.ready => isArabic ? 'جاهز للقراءة' : 'Ready to read',
      ReadingStatus.reading => isArabic ? 'جاري القراءة' : 'Reading',
      ReadingStatus.paused => isArabic ? 'القراءة متوقفة مؤقتًا' : 'Paused',
      ReadingStatus.finished => isArabic ? 'انتهت القراءة' : 'Reading finished',
    };
  }
}
