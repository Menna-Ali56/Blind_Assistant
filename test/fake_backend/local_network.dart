import 'dart:io';

/// Sends every address of a test to one server on this computer
///
/// The app still sees the https addresses of a real build
class LocalNetwork extends HttpOverrides {
  LocalNetwork(this.port);

  final int port;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory = (_, _, _) =>
            Socket.startConnect(InternetAddress.loopbackIPv4, port);
}
