import '../domain/catalog/command_catalog.dart';
import '../domain/entities/command_locale.dart';
import 'session_command_ids.dart';

KeywordGroup _group(String id, List<String> ar, List<String> en) =>
    KeywordGroup(
      id: id,
      phrases: {CommandLocale.arEg: ar, CommandLocale.enUs: en},
    );

/// The voice model knows these in Arabic only
/// They stay last in the table so a longer phrase of a feature wins
final List<KeywordGroup> sessionKeywordGroups = [
  _group(SessionCommandIds.pause, const ['وقف'], const ['pause']),
  _group(SessionCommandIds.resume, const ['كمل'], const ['resume']),
  _group(SessionCommandIds.repeat, const ['كرر'], const ['repeat']),
  _group(SessionCommandIds.cancel, const ['الغاء'], const ['cancel']),
];
