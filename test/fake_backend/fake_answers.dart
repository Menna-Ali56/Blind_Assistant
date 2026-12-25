import '../core/network/contract_files.dart';

const String accessToken = 'access-1';
const String refreshToken = 'refresh-1';
const String capability = 'capability-1';
const String deletionId = 'deletion-1';
const String taskId = 'task-1';
const String spokenAnswer = 'the bus stops across the street';
const String photoAnswer = 'the door is open';

/// The body of a contract fixture with or without its envelope
Object fixture(String name) {
  final json = readContract('fixtures/success/$name.json')! as Map;
  return json['data'] as Object? ?? json;
}

Map<String, Object?> envelope(Object? data, [int status = 200]) => {
  'success': true,
  'statusCode': status,
  'data': data,
  'timestamp': '2026-11-13T10:30:00.000Z',
};

Map<String, Object?> problem(int status, String code) => {
  'success': false,
  'statusCode': status,
  'errorCode': code,
  'message': 'test',
  'details': const <String>[],
  'timestamp': '2026-11-13T10:30:00.000Z',
};

const Map<String, Object?> tokens = {
  'accessToken': accessToken,
  'refreshToken': refreshToken,
};

Map<String, Object?> deletion(String status) => {
  'id': deletionId,
  'status': status,
  'stageStatus': const <String, Object?>{},
  'acceptedAt': '2026-11-13T10:30:00.000Z',
  'completedAt': status == 'COMPLETED' ? '2026-11-13T10:31:00.000Z' : null,
  'failureCode': null,
};

Map<String, Object?> task(String status, {Object? result}) => {
  'id': taskId,
  'taskType': 'ocr',
  'status': status,
  'errorCode': null,
  'result': ?result,
};

const Map<String, Object?> openAnswer = {
  'userInput': 'where does the bus stop',
  'detectedIntent': 'DESCRIBE_SCENE',
  'confidence': 0.9,
  'spokenResponse': spokenAnswer,
  'actionToTriggerOnMobile': null,
};

/// The shapes below are asked for by the app and not agreed yet
const Map<String, Object?> askAnswer = {
  'answer': photoAnswer,
  'confidence': 0.9,
};

const List<Object?> places = [
  {'name': 'Library', 'latitude': 0.001, 'longitude': 0.0},
];

const Map<String, Object?> walk = {
  'steps': [
    {
      'instruction': 'Go straight',
      'distanceMeters': 111,
      'latitude': 0.001,
      'longitude': 0.0,
      'source': 'test map',
      'verified': true,
    },
  ],
};
