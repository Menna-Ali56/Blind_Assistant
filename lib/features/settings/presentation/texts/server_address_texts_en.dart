import '../../../../core/network/server_address_constants.dart';
import 'server_address_texts.dart';

const ServerAddressTexts englishServerAddressTexts = ServerAddressTexts(
  sectionTitle: 'SERVER CONNECTION',
  rowTitle: 'Server address',
  fieldLabel: 'Server address',
  fieldHint: ServerAddressConstants.exampleUrl,
  saveButton: 'Save',
  saveHint: 'Validate and save server address',
  testButton: 'Test',
  testHint: 'Check connection to server health endpoint',
  testingLabel: 'Testing connection',
  savedMessage: 'Server address saved',
  invalidMessage: 'Enter a valid http or https server address with a host',
  testSuccessMessage: 'Server connection succeeded',
  testFailedMessage: 'Could not reach the server',
  setupRequiredSpeech:
      'Please enter and save the server address before using cloud features',
  notSetValue: 'Not set',
);
