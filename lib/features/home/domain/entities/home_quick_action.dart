import 'package:flutter/material.dart';

import '../../../../core/navigation/app_destination.dart';

enum HomeTone { teal, blue, purple, green }

enum HomeCard { objects, readText, money, scene, safeWalk, indoor }

/// A card that starts a feature directly and does not open a page
enum HomeFlow { currency, sceneDescription, obstacles, indoorNavigation }

class HomeQuickAction {
  const HomeQuickAction({
    required this.card,
    required this.icon,
    required this.tone,
    required this.destination,
    this.flow,
  });

  final HomeCard card;
  final IconData icon;
  final HomeTone tone;
  final AppDestination destination;
  final HomeFlow? flow;
}

/// Only features that work on the phone get a card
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
];
