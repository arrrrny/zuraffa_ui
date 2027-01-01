// The Lucide icon vocabulary shared by the v8 display renderers.
//
// Extracted from the retired v7 uinode mapper (ZUI-33-02, issue #154) so the
// v8 `ZfaIconNode` renderer keeps the exact curated wire-name contract.
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Resolves a wire icon name (kebab or snake case) to the Lucide glyph.
/// Unknown names fall back to `circleAlert` and never throw.
IconData resolveLucideIcon(String name) {
  // lowerCamel: the first word stays lowercase so 'chevron-right' becomes
  // 'chevronRight' — the exact key shape of `_lucideByCamel`.
  final parts = name.split(RegExp('[-_]'));
  final camel = parts.isEmpty || parts.first.isEmpty
      ? ''
      : parts.first +
            parts
                .skip(1)
                .map(
                  (part) => part.isEmpty
                      ? ''
                      : part[0].toUpperCase() + part.substring(1),
                )
                .join();
  return _lucideByCamel[camel] ?? LucideIcons.circleAlert;
}

/// Curated subset of the Lucide vocabulary (kebab-to-camel wire names).
/// Extending it is additive; unknown names fall back to `circleAlert` and
/// never throw.
final Map<String, IconData> _lucideByCamel = _buildLucideMap();

Map<String, IconData> _buildLucideMap() => {
  'plus': LucideIcons.plus,
  'minus': LucideIcons.minus,
  'check': LucideIcons.check,
  'x': LucideIcons.x,
  'search': LucideIcons.search,
  'settings': LucideIcons.settings,
  'user': LucideIcons.user,
  'users': LucideIcons.users,
  'home': LucideIcons.home,
  'menu': LucideIcons.menu,
  'chevronRight': LucideIcons.chevronRight,
  'chevronLeft': LucideIcons.chevronLeft,
  'chevronDown': LucideIcons.chevronDown,
  'chevronUp': LucideIcons.chevronUp,
  'circleAlert': LucideIcons.circleAlert,
  'circleCheck': LucideIcons.circleCheck,
  'info': LucideIcons.info,
  'trash': LucideIcons.trash,
  'pencil': LucideIcons.pencil,
  'download': LucideIcons.download,
  'upload': LucideIcons.upload,
  'star': LucideIcons.star,
  'heart': LucideIcons.heart,
  'bell': LucideIcons.bell,
  'calendar': LucideIcons.calendar,
  'clock': LucideIcons.clock,
  'mail': LucideIcons.mail,
  'phone': LucideIcons.phone,
  'image': LucideIcons.image,
  'camera': LucideIcons.camera,
  'arrowRight': LucideIcons.arrowRight,
  'arrowLeft': LucideIcons.arrowLeft,
  'arrowUp': LucideIcons.arrowUp,
  'arrowDown': LucideIcons.arrowDown,
  'logOut': LucideIcons.logOut,
  'filter': LucideIcons.filter,
  'eye': LucideIcons.eye,
  'eyeOff': LucideIcons.eyeOff,
  'lock': LucideIcons.lock,
  'copy': LucideIcons.copy,
  'share': LucideIcons.share,
  'play': LucideIcons.play,
  'pause': LucideIcons.pause,
  'loaderCircle': LucideIcons.loaderCircle,
  'shoppingCart': LucideIcons.shoppingCart,
};
