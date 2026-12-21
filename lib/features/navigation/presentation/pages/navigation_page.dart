import 'package:flutter/material.dart' hide NavigationDestination;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/widgets/screen_scaffold.dart';
import '../../../qr_scanner/qr_scanner_route.dart';
import '../../contracts/active_navigation.dart';
import '../../flow/navigation_state.dart';
import '../cubit/navigation_cubit.dart';
import '../navigation_cubit_controller.dart';
import '../navigation_page_voice.dart';
import '../texts/navigation_page_texts_lookup.dart';
import '../widgets/navigation_body.dart';

/// Production indoor navigation screen: pick a place, scan the start code,
/// then follow the spoken steps. The voice assistant steers it through
/// [ActiveNavigation].
class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  late final NavigationCubit _cubit;
  late final NavigationCubitController _controller;
  late final ActiveNavigation _active;
  late final NavigationPageVoice _voice;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<NavigationCubit>();
    _active = sl<ActiveNavigation>();
    _voice = sl<NavigationPageVoice>();
    _controller = NavigationCubitController(cubit: _cubit, onScan: _scan);
    _active.attach(_controller);
    _cubit.start();
  }

  @override
  void dispose() {
    _active.detach(_controller);
    super.dispose();
  }

  Future<void> _scan() async {
    if (_scanning || !mounted || _cubit.state is! NavigationAwaitingStart) {
      return;
    }
    _scanning = true;
    final code = await context.push<String>(qrScannerPath);
    _scanning = false;
    if (!mounted || code == null) return;
    if (_cubit.state is NavigationAwaitingStart) _cubit.startPointFound(code);
  }

  void _onState(BuildContext context, NavigationState state) {
    switch (state) {
      case NavigationAwaitingStart():
        _scan();
      case NavigationSelecting(:final destinations):
        _voice.destinations([for (final item in destinations) item.name]);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final texts = navigationPageTextsFor(languageCode);
    return ScreenScaffold(
      title: texts.title,
      child: BlocListener<NavigationCubit, NavigationState>(
        listenWhen: (previous, current) =>
            previous.runtimeType != current.runtimeType,
        listener: _onState,
        child: NavigationBody(
          texts: texts,
          languageCode: languageCode,
          onScan: _scan,
        ),
      ),
    );
  }
}
