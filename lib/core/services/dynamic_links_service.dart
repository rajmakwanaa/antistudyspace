// ignore_for_file: deprecated_member_use
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DynamicLinksService {
  static Future<void> initLinks(GoRouter router) async {
    // 1. Get initial dynamic link if app is opened by a link
    try {
      final initialLink = await FirebaseDynamicLinks.instance.getInitialLink();
      if (initialLink != null) {
        final Uri deepLink = initialLink.link;
        _handleLink(deepLink, router);
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }

    // 2. Listen to links while app is in foreground/background
    FirebaseDynamicLinks.instance.onLink
        .listen((pendingDynamicLinkData) {
          final Uri deepLink = pendingDynamicLinkData.link;
          _handleLink(deepLink, router);
        })
        .onError((error) {
          debugPrint('Error listening to dynamic links: $error');
        });
  }

  static void _handleLink(Uri link, GoRouter router) {
    debugPrint('Received Deep Link: $link');
    // e.g. https://studyspace.app/join?code=ABCDE
    if (link.path.contains('/join')) {
      final code = link.queryParameters['code'];
      if (code != null) {
        // We push to the join room screen and possibly pass the code
        // Based on the app_router.dart, it's just /rooms/join
        // We might need to pass it as an extra or query param if the screen supports it
        router.push('/rooms/join', extra: {'code': code});
      }
    }
  }

  static Future<String> generateRoomLink(String roomCode) async {
    try {
      final String dynamicLinkDomain =
          'studyspaceapp.page.link'; // Replace with real domain

      final dynamicLinkParams = DynamicLinkParameters(
        link: Uri.parse('https://studyspace.app/join?code=$roomCode'),
        uriPrefix: 'https://$dynamicLinkDomain',
        androidParameters: const AndroidParameters(
          packageName: 'com.antigravity.studyspace',
          minimumVersion: 1,
        ),
        iosParameters: const IOSParameters(
          bundleId: 'com.antigravity.studyspace',
          minimumVersion: '1.0.0',
        ),
      );

      final dynamicLink = await FirebaseDynamicLinks.instance.buildShortLink(
        dynamicLinkParams,
      );
      return dynamicLink.shortUrl.toString();
    } catch (e) {
      debugPrint('Error generating dynamic link: $e');
      // Fallback
      return 'https://studyspace.app/join?code=$roomCode';
    }
  }
}
