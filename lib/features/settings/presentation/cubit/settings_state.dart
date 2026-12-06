import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures/failure.dart';
import '../../../../core/network/server_address_constants.dart';
import '../../domain/entities/app_settings.dart';
import 'server_address_feedback.dart';

enum SettingsStatus { loading, ready }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.loading,
    this.settings = const AppSettings(),
    this.failure,
    this.justDeleted = false,
    this.serverAddress = ServerAddressConstants.empty,
    this.testingServer = false,
    this.serverFeedback,
  });

  final SettingsStatus status;
  final AppSettings settings;
  final Failure? failure;
  final bool justDeleted;
  final String serverAddress;
  final bool testingServer;
  final ServerAddressFeedback? serverFeedback;

  SettingsState copyWith({
    SettingsStatus? status,
    AppSettings? settings,
    Failure? failure,
    bool clearFailure = false,
    bool? justDeleted,
    String? serverAddress,
    bool? testingServer,
    ServerAddressFeedback? serverFeedback,
    bool clearServerFeedback = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      failure: clearFailure ? null : (failure ?? this.failure),
      justDeleted: justDeleted ?? this.justDeleted,
      serverAddress: serverAddress ?? this.serverAddress,
      testingServer: testingServer ?? this.testingServer,
      serverFeedback: clearServerFeedback
          ? null
          : (serverFeedback ?? this.serverFeedback),
    );
  }

  @override
  List<Object?> get props => [
    status,
    settings,
    failure,
    justDeleted,
    serverAddress,
    testingServer,
    serverFeedback,
  ];
}
