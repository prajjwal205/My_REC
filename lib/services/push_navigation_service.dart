import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:sdc/pages/shop_detail_page.dart';
import 'package:sdc/pages/restaurant_detail_page.dart';

class PushNavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  // Call this from main.dart
  static Future<void> initialize() async {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleNavigation(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleNavigation(message);
      }
    });
  }

  static void _handleNavigation(RemoteMessage message) {
    final data = message.data;
    if (data.isEmpty) return;

    // SHOP NOTIFICATION
    if (data['type'] == 'shop') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ShopDetailPage(
            vendorId: data['vendorId'],
            name: data['name'] ?? '',
            description: data['description'] ?? '',
            imageUrl: data['imageUrl'] ?? '',
            whatsappNumber: data['whatsappNumber'],
          ),
        ),
      );
    }

    // RESTAURANT NOTIFICATION
    else if (data['type'] == 'restaurant') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => RestaurantDetailPage(
            vendorId: data['vendorId'],
            restaurantName: data['name'] ?? '',
            restaurantWhatsApp: data['whatsappNumber'] ?? '',
          ),
        ),
      );
    }
  }
}
