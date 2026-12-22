/// The programmatic X-Ray action hook (issue 266).
///
/// A generated `zfa_xray.dart` exposes `ZfaXrayActionHandler` through
/// `ZfaXrayHook.setActionHandler`; an E2E driver then addresses a rendered UI
/// by contract id (or semantics label) instead of by coordinates or widget
/// keys:
///
/// ```json
/// {"action": "tap", "contractId": "collection.listView[42]"}
/// {"action": "enterText", "contractId": "form.email", "text": "a@b.c"}
/// {"action": "select", "contractId": "form.country", "option": "Türkiye"}
/// {"action": "scrollIntoView", "contractId": "row.42"}
/// {"action": "waitFor", "contractId": "toast.saved", "text": "Saved"}
/// ```
///
/// Every action is answered with a JSON result: `ok`, the addressed
/// `contractId`, the post-action node (`node`) and, on a refusal, an `error`.
/// `query` reads the live tree without acting on it.
///
/// Everything here is debug/profile-only: a release-mode handler refuses
/// every request and captures nothing.
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';

/// The action hook a generated `zfa_xray.dart` forwards to.
///
/// Implementations live on the UI side ([ZfaXrayElementActionHandler] drives
/// the mounted element tree); the generated file only relays VM-service
/// calls, so neither package imports the other.
abstract interface class ZfaXrayActionHandler {
  /// Runs one action request and answers its JSON result.
  Future<Map<String, Object?>> act(Map<String, Object?> request);

  /// Reads the live tree, filtered by the request's selectors.
  Map<String, Object?> query(Map<String, Object?> request);
}

/// A [ZfaXrayActionHandler] over a mounted element tree.
///
/// [root] is read lazily on every call: the handler is created in
/// `initState`, when the element is mounted but its subtree is not built yet.
final class ZfaXrayElementActionHandler implements ZfaXrayActionHandler {
  /// Creates a handler over [root].
  ZfaXrayElementActionHandler(this.root, {ZfaXrayBuildMode? mode})
    : _mode = mode;

  /// The element the capture/action walk starts from.
  final Element Function() root;

  final ZfaXrayBuildMode? _mode;

  int _pointer = 0x1000;

  /// The build mode this handler runs under.
  ZfaXrayBuildMode get mode => _mode ?? ZfaXrayBuildMode.current;

  /// Whether this handler can act in the current build mode.
  bool get isEnabled => mode.isEnabled;

  @override
  Future<Map<String, Object?>> act(Map<String, Object?> request) async {
    if (!isEnabled) {
      return _refused('xray actions are disabled in release mode');
    }
    final action = '${request['action'] ?? ''}';
    if (action.isEmpty) return _refused('request carries no action');
    if (action == 'waitFor') return await _waitFor(request);
    final selector = _selectorOf(request);
    final element = _findElement(selector.$1, selector.$2);
    if (element == null) {
      return _refused('no element matches ${selector.$1}=${selector.$2}');
    }
    switch (action) {
      case 'tap':
        await _tap(element);
      case 'longPress':
        await _tap(element, hold: kLongPressTimeout);
      case 'enterText':
        final failure = _enterText(element, '${request['text'] ?? ''}');
        if (failure != null) return failure;
      case 'toggle':
        await _tap(element);
      case 'select':
        final failure = await _select(element, request);
        if (failure != null) return failure;
      case 'slide':
        await _slide(element, request);
      case 'scrollIntoView':
        await Scrollable.ensureVisible(element, alignment: 0.5);
      default:
        return _refused('unsupported action "$action"');
    }
    final node = _nodeFor(selector.$1, selector.$2);
    return <String, Object?>{
      'ok': true,
      'action': action,
      'contractId': node?.contractId ?? selector.$2,
      'node': node?.debugJson(),
    };
  }

  @override
  Map<String, Object?> query(Map<String, Object?> request) {
    if (!isEnabled) {
      return <String, Object?>{'count': 0, 'matches': <Object?>[]};
    }
    final snapshot = _snapshot();
    final matches = <Map<String, Object?>>[
      for (final entry in snapshot.byContractId.entries)
        if (_matches(entry.key, entry.value, request)) entry.value.debugJson(),
    ];
    return <String, Object?>{'count': matches.length, 'matches': matches};
  }

  // ---------------------------------------------------------------------
  // Addressing
  // ---------------------------------------------------------------------

  Element get _root => ZfaXrayElementCapture.effectiveRoot(root());

  ZfaXrayTreeSnapshot _snapshot() => ZfaXrayElementCapture.capture(
    root(),
    context: ZfaXrayCaptureContext(mode: mode),
  );

  /// The selector pair a request addresses: `contractId` or `semanticsLabel`.
  (String, String) _selectorOf(Map<String, Object?> request) {
    final contractId = request['contractId'];
    if (contractId is String && contractId.isNotEmpty) {
      return ('contractId', contractId);
    }
    final label = request['semanticsLabel'];
    if (label is String && label.isNotEmpty) return ('semanticsLabel', label);
    return ('contractId', '');
  }

  Element? _findElement(String kind, String value) {
    if (value.isEmpty) return null;
    Element? rowScoped;
    Element? byLabel;

    Element? walk(Element element, ZfaRowScopeData? row) {
      var current = row;
      final widget = element.widget;
      if (widget is ZfaRowScopeData) current = widget;
      if (widget is ZfaContractMarker) {
        final id = widget.resolvedContractId(current);
        if (id == value) return element;
        if (kind == 'contractId' &&
            rowScoped == null &&
            id.startsWith('$value[')) {
          rowScoped = element;
        }
        if (kind == 'semanticsLabel' && byLabel == null) {
          final label = _labelOf(element);
          if (label == value) byLabel = element;
        }
      }
      Element? found;
      element.visitChildren((child) {
        if (found != null) return;
        if (!child.debugIsActive) return;
        found = walk(child, current);
      });
      return found;
    }

    return walk(_root, null) ?? rowScoped ?? byLabel;
  }

  /// Every marker node matching [kind]=[value] in the live capture.
  Iterable<ZfaXrayNodeSnapshot> _nodesFor(String kind, String value) =>
      _snapshot().byContractId.entries
          .where(
            (entry) => _matches(entry.key, entry.value, <String, Object?>{
              kind: value,
            }),
          )
          .map((entry) => entry.value);

  /// The first marker node with [kind]=[value] in the live capture.
  ZfaXrayNodeSnapshot? _nodeFor(String kind, String value) {
    final matches = _nodesFor(kind, value);
    return matches.isEmpty ? null : matches.first;
  }

  static bool _matches(
    String key,
    ZfaXrayNodeSnapshot node,
    Map<String, Object?> request,
  ) {
    for (final entry in request.entries) {
      final value = entry.value;
      if (value == null) continue;
      final text = '$value';
      switch (entry.key) {
        case 'contractId':
          final exact = key == text || node.contractId == text;
          final rowScoped = node.contractId.startsWith('$text[');
          if (!exact && !rowScoped) return false;
        case 'semanticsLabel':
          if (node.semanticsLabel != text) return false;
        case 'text':
          final resolved = node.resolvedText ?? node.text ?? '';
          if (!resolved.contains(text)) return false;
        case 'layer':
          if (node.layer != text) return false;
        case 'action':
          if (!node.interactiveActions.contains(text)) return false;
      }
    }
    return true;
  }

  static String? _labelOf(Element element) {
    final marker = element.widget;
    if (marker is! ZfaContractMarker) return null;
    return ZfaXrayElementCapture.labelOf(element);
  }

  // ---------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------

  Offset _centerOf(Element element) {
    final box = _renderBoxOf(element);
    if (box == null) return Offset.zero;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  RenderBox? _renderBoxOf(Element element) {
    final renderObject = element.renderObject;
    if (renderObject is RenderBox && renderObject.hasSize) return renderObject;
    RenderBox? found;
    element.visitChildren((child) {
      if (found != null) return;
      if (!child.debugIsActive) return;
      found = _renderBoxOf(child);
    });
    return found;
  }

  void _dispatch(PointerEvent event) =>
      GestureBinding.instance.handlePointerEvent(event);

  Future<void> _tap(Element element, {Duration hold = Duration.zero}) async {
    final position = _centerOf(element);
    final pointer = _pointer++;
    _dispatch(PointerDownEvent(pointer: pointer, position: position));
    if (hold > Duration.zero) await Future<void>.delayed(hold);
    _dispatch(PointerUpEvent(pointer: pointer, position: position));
  }

  Future<void> _slide(
    Element element,
    Map<String, Object?> request,
  ) async {
    final dx = _number(request['dx']) ?? 0;
    final dy = _number(request['dy']) ?? 0;
    final start = _centerOf(element);
    final pointer = _pointer++;
    _dispatch(PointerDownEvent(pointer: pointer, position: start));
    const steps = 5;
    for (var step = 1; step <= steps; step++) {
      _dispatch(
        PointerMoveEvent(
          pointer: pointer,
          position: start + Offset(dx, dy) * (step / steps),
        ),
      );
    }
    _dispatch(
      PointerUpEvent(pointer: pointer, position: start + Offset(dx, dy)),
    );
  }

  static double? _number(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };

  /// Writes [text] into the first editable field under [element].
  Map<String, Object?>? _enterText(Element element, String text) {
    final editable = _firstStateOf<EditableTextState>(element);
    if (editable == null) {
      return _refused('no editable text field under the target');
    }
    editable.widget.focusNode.requestFocus();
    editable.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    return null;
  }

  /// Taps the option [request] names, or the target itself when it is the
  /// option (a dropdown item, a menu entry).
  Future<Map<String, Object?>?> _select(
    Element element,
    Map<String, Object?> request,
  ) async {
    final option =
        '${request['option'] ?? request['value'] ?? request['text'] ?? ''}';
    if (option.isEmpty) return _refused('select carries no option');
    final target = _findByText(option);
    if (target == null) {
      return _refused(
        'no rendered option "$option" — open the select overlay first',
      );
    }
    await _tap(target);
    return null;
  }

  /// The last element in paint order whose text is [text].
  ///
  /// Last, not first: an overlay option paints above the closed select's
  /// selected label, which repeats the same text.
  Element? _findByText(String text) {
    Element? found;
    void visit(Element element) {
      final widget = element.widget;
      if (widget is Text &&
          (widget.data == text || widget.textSpan?.toPlainText() == text)) {
        found = element;
      } else if (widget is RichText && widget.text.toPlainText() == text) {
        found = element;
      }
      element.visitChildren(visit);
    }

    visit(_root);
    return found;
  }

  T? _firstStateOf<T extends State>(Element element) {
    final candidate = element is StatefulElement ? element.state : null;
    if (candidate is T) return candidate;
    T? found;
    element.visitChildren((child) {
      if (found != null) return;
      if (!child.debugIsActive) return;
      found = _firstStateOf<T>(child);
    });
    return found;
  }

  Future<Map<String, Object?>> _waitFor(Map<String, Object?> request) async {
    final selector = _selectorOf(request);
    final expectedText = request['text'];
    final timeout = Duration(
      milliseconds: (request['timeoutMs'] as num?)?.toInt() ?? 5000,
    );
    const interval = Duration(milliseconds: 16);
    final attempts = timeout.inMilliseconds ~/ interval.inMilliseconds;
    for (var attempt = 0; attempt <= attempts; attempt++) {
      ZfaXrayNodeSnapshot? matched;
      for (final node in _nodesFor(selector.$1, selector.$2)) {
        final textMatches =
            expectedText == null ||
            (node.resolvedText ?? node.text ?? '').contains('$expectedText');
        if (textMatches) {
          matched = node;
          break;
        }
      }
      if (matched != null) {
        return <String, Object?>{
          'ok': true,
          'action': 'waitFor',
          'contractId': matched.contractId,
          'node': matched.debugJson(),
        };
      }
      if (attempt == attempts) break;
      await Future<void>.delayed(interval);
    }
    return _refused(
      'timed out after ${timeout.inMilliseconds}ms waiting for '
      '${selector.$1}=${selector.$2}',
    );
  }

  static Map<String, Object?> _refused(String message) => <String, Object?>{
    'ok': false,
    'error': message,
  };
}
