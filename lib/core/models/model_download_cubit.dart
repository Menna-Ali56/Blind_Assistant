import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../cubit/base_cubit.dart';
import '../errors/failures/failures.dart';
import 'model_manifest.dart';
import 'model_repository.dart';

enum ModelStage { idle, checking, available, downloading, ready, failed }

class ModelDownloadState extends Equatable {
  const ModelDownloadState(this.stage, {this.progress = 0, this.failure});

  final ModelStage stage;
  final double progress;
  final Failure? failure;

  @override
  List<Object?> get props => [stage, progress, failure];
}

class ModelDownloadCubit extends BaseCubit<ModelDownloadState> {
  ModelDownloadCubit(this._repository, this.modelId)
    : super(const ModelDownloadState(ModelStage.idle));

  final ModelRepository _repository;
  final String modelId;
  ModelManifest? _manifest;
  CancelToken? _cancel;

  bool get _busy =>
      state.stage == ModelStage.checking ||
      state.stage == ModelStage.downloading;

  Future<void> check() async {
    if (_busy) return;
    safeEmit(const ModelDownloadState(ModelStage.checking));
    final result = await _repository.check(modelId);
    result.fold(
      onSuccess: (check) {
        _manifest = check.manifest;
        safeEmit(
          ModelDownloadState(
            check.status == ModelStatus.upToDate
                ? ModelStage.ready
                : ModelStage.available,
          ),
        );
      },
      onFailure: _fail,
    );
  }

  Future<void> download() async {
    final manifest = _manifest;
    if (manifest == null || _busy) return;
    _cancel = CancelToken();
    safeEmit(const ModelDownloadState(ModelStage.downloading));
    var last = 0;
    final result = await _repository.install(
      manifest,
      cancel: _cancel,
      onProgress: (value) {
        // one update per percent keeps the UI and screen reader calm
        final percent = (value * 100).floor();
        if (percent == last) return;
        last = percent;
        safeEmit(
          ModelDownloadState(ModelStage.downloading, progress: percent / 100),
        );
      },
    );
    result.fold(
      onSuccess: (_) => safeEmit(const ModelDownloadState(ModelStage.ready)),
      onFailure: (failure) => failure is CancelledFailure
          ? safeEmit(const ModelDownloadState(ModelStage.available))
          : _fail(failure),
    );
  }

  void cancel() => _cancel?.cancel();

  void _fail(Failure failure) =>
      safeEmit(ModelDownloadState(ModelStage.failed, failure: failure));

  @override
  Future<void> close() {
    cancel();
    return super.close();
  }
}
