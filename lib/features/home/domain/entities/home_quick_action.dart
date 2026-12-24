import 'package:flutter/material.dart';

import '../../../../core/execution/feature_switches.dart';
import '../../../../core/navigation/app_destination.dart';

enum HomeTone { teal, blue, purple, green }

enum HomeCard { objects, readText, money, scene, safeWalk, indoor, walkTo }

/// A card that starts a feature directly and does not open a page
enum HomeFlow {
  currency,
  sceneDescription,
  obstacles,
  indoorNavigation,
  walkingRoute,
}

class HomeQuickAction {
  const HomeQuickAction({
    required this.card,
    required this.icon,
    required this.tone,
    required this.destination,
    this.flow,
    this.isReady = true,
  });

  final HomeCard card;
  final IconData icon;
  final HomeTone tone;
  final AppDestination destination;
  final HomeFlow? flow;

  /// False while its service is missing, the card then says so
  final bool isReady;
}

const List<HomeQuickAction> homeQuickActions = [
  HomeQuickAction(
    card: HomeCard.objects,
    icon: Icons.camera_alt_outlined,
    tone: HomeTone.teal,
    destination: AppDestination.detect,
  ),
  HomeQuickAction(
    card: HomeCard.readText,
    icon: Icons.text_fields,
    tone: HomeTone.blue,
    destination: AppDestination.read,
  ),
  HomeQuickAction(
    card: HomeCard.money,
    icon: Icons.account_balance_wallet_outlined,
    tone: HomeTone.purple,
    destination: AppDestination.detect,
    flow: HomeFlow.currency,
  ),
  HomeQuickAction(
    card: HomeCard.scene,
    icon: Icons.landscape_outlined,
    tone: HomeTone.teal,
    destination: AppDestination.detect,
    flow: HomeFlow.sceneDescription,
  ),
  HomeQuickAction(
    card: HomeCard.safeWalk,
    icon: Icons.route_outlined,
    tone: HomeTone.green,
    destination: AppDestination.detect,
    flow: HomeFlow.obstacles,
  ),
  HomeQuickAction(
    card: HomeCard.indoor,
    icon: Icons.qr_code_scanner,
    tone: HomeTone.blue,
    destination: AppDestination.detect,
    flow: HomeFlow.indoorNavigation,
  ),
  HomeQuickAction(
    card: HomeCard.walkTo,
    icon: Icons.directions_walk,
    tone: HomeTone.green,
    destination: AppDestination.detect,
    flow: HomeFlow.walkingRoute,
    isReady: FeatureSwitches.walkingRoutes,
  ),
];

/// A service that is still closed has no card, by voice it says so
final List<HomeQuickAction> shownHomeActions = [
  for (final action in homeQuickActions)
    if (action.isReady) action,
];
