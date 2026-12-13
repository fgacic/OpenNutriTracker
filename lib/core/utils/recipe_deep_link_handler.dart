import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/shared_payload_router.dart';
import 'package:opennutritracker/features/recipes/presentation/screens/import_recipe_scanner_screen.dart';

/// Opens a shared recipe code from a link, so a code produced outside the
/// app (another device, a note, an AI assistant) imports with one tap
/// instead of copy → recipes → import → paste.
///
/// Accepted forms:
///   opennutritracker://import?code=H4sI...
///   opennutritracker://import/H4sI...
///
/// The code is the same gzip + base64url payload the recipe QR / paste-code
/// flow already reads, and it lands on the same confirm dialog, so nothing
/// is saved without the user tapping OK.
class RecipeDeepLinkHandler {
  RecipeDeepLinkHandler._();

  static final RecipeDeepLinkHandler instance = RecipeDeepLinkHandler._();

  static const scheme = 'opennutritracker';
  static const importHost = 'import';

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final _log = Logger('RecipeDeepLinkHandler');

  StreamSubscription<Uri>? _subscription;
  String? _pendingCode;
  String? _lastHandledCode;
  bool _ready = false;

  /// Starts listening. Safe to call more than once.
  void init() {
    if (_subscription != null) return;
    final appLinks = AppLinks();
    _subscription = appLinks.uriLinkStream.listen(
      handleUri,
      onError: (Object e) => _log.warning('Deep link error: $e'),
    );
    // The stream already replays links that arrived before it was
    // listened to; the initial link is read too for platforms that don't,
    // and the duplicate check in [handleUri] drops the second copy.
    unawaited(appLinks.getInitialLink().then((uri) {
      if (uri != null) handleUri(uri);
    }).catchError((Object e) {
      _log.warning('Initial deep link error: $e');
    }));
  }

  /// Called once the main screen is up. Links that arrive during splash or
  /// onboarding wait here; pushed earlier, the splash screen's
  /// pushReplacement would remove them again.
  void markReady() {
    _ready = true;
    _flush();
  }

  /// Returns the share code carried by [uri], or null when [uri] is not an
  /// import link.
  static String? extractCode(Uri uri) {
    if (uri.scheme.toLowerCase() != scheme ||
        uri.host.toLowerCase() != importHost) {
      return null;
    }
    final fromQuery = uri.queryParameters['code'];
    final raw = (fromQuery != null && fromQuery.isNotEmpty)
        ? fromQuery
        : (uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null);
    final code = raw?.trim();
    return (code == null || code.isEmpty) ? null : code;
  }

  void handleUri(Uri uri) {
    final code = extractCode(uri);
    if (code == null) return;
    if (code == _lastHandledCode || code == _pendingCode) return;
    if (classifySharedPayload(code) != SharedPayloadKind.recipe) {
      _log.info('Deep link ignored: not a shared recipe code');
      return;
    }
    _pendingCode = code;
    _flush();
  }

  void _flush() {
    final code = _pendingCode;
    if (!_ready || code == null) return;
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    _pendingCode = null;
    _lastHandledCode = code;
    unawaited(navigator.pushNamed(
      NavigationOptions.importRecipeScannerRoute,
      arguments: ImportRecipeScannerArguments(initialCode: code),
    ));
  }
}
