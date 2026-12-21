import 'package:flutter/material.dart';

import '../../../../core/navigation/app_destination.dart';
import '../../presentation/texts/home_texts.dart';

enum HomeTone { teal, blue, purple, coral, amber, green }

/// A card that starts a feature directly and does not open a page
enum HomeFlow { currency, sceneDescription, indoorNavigation }

class HomeQuickAction {
  const HomeQuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.destination,
    this.flow,
    this.hint,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final HomeTone tone;
  final AppDestination destination;
  final HomeFlow? flow;
  final String? hint;
}

const List<HomeQuickAction> homeQuickActions = [
  HomeQuickAction(
    title: HomeTexts.identifyObjectsTitle,
    subtitle: HomeTexts.identifyObjectsSubtitle,
    icon: Icons.camera_alt_outlined,
    tone: HomeTone.teal,
    destination: AppDestination.detect,
  ),
  HomeQuickAction(
    title: HomeTexts.readTextTitle,
    subtitle: HomeTexts.readTextSubtitle,
    icon: Icons.text_fields,
    tone: HomeTone.blue,
    destination: AppDestination.read,
  ),
  HomeQuickAction(
    title: HomeTexts.recognizeMoneyTitle,
    subtitle: HomeTexts.recognizeMoneySubtitle,
    icon: Icons.account_balance_wallet_outlined,
    tone: HomeTone.purple,
    destination: AppDestination.detect,
    flow: HomeFlow.currency,
    hint: HomeTexts.recognizeMoneyHint,
  ),
  HomeQuickAction(
    title: HomeTexts.describeSceneTitle,
    subtitle: HomeTexts.describeSceneSubtitle,
    icon: Icons.landscape_outlined,
    tone: HomeTone.teal,
    destination: AppDestination.detect,
    flow: HomeFlow.sceneDescription,
    hint: HomeTexts.describeSceneHint,
  ),
  HomeQuickAction(
    title: HomeTexts.detectColorsTitle,
    subtitle: HomeTexts.detectColorsSubtitle,
    icon: Icons.palette_outlined,
    tone: HomeTone.coral,
    destination: AppDestination.detect,
  ),
  HomeQuickAction(
    title: HomeTexts.readExpressionsTitle,
    subtitle: HomeTexts.readExpressionsSubtitle,
    icon: Icons.sentiment_satisfied_alt_outlined,
    tone: HomeTone.amber,
    destination: AppDestination.detect,
  ),
  HomeQuickAction(
    title: HomeTexts.safeNavigationTitle,
    subtitle: HomeTexts.safeNavigationSubtitle,
    icon: Icons.route_outlined,
    tone: HomeTone.green,
    destination: AppDestination.detect,
  ),
  HomeQuickAction(
    title: HomeTexts.indoorNavigationTitle,
    subtitle: HomeTexts.indoorNavigationSubtitle,
    icon: Icons.qr_code_scanner,
    tone: HomeTone.blue,
    destination: AppDestination.detect,
    flow: HomeFlow.indoorNavigation,
    hint: HomeTexts.indoorNavigationHint,
  ),
];
