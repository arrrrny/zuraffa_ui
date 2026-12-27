/// The programmatic X-Ray action hook (issue 266).
///
/// A generated `zfa_xray.dart` exposes `ZfaXrayActionHandler` through the
/// optional `ZfaXrayActionHook.setActionHandler`; an E2E driver then addresses
/// a rendered UI by contract id (or semantics label) instead of by
/// coordinates or widget keys:
///
/// ```json
/// {"action": "tap", "contractId": "collection.listView[42]"}
/// {"action": "enterText", "contractId": "form.email", "text": "a@b.c"}
/// {"action": "select", "contractId": "form.country", "option": "Türkiye"}
/// {"action": "scrollIntoView", "contractId": "row.42"}
/// {"action": "waitFor", "contractId": "toast.saved", "text": "Saved"}
/// {"action": "waitIdle", "timeoutMs": 5000}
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

  final Map<int, HitTestResult> _hitTests = <int, HitTestResult>{};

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
    if (action == 'waitIdle') return await _waitIdle(request);
    final selector = _selectorOf(request);
    final element = _findElement(selector.$1, selector.$2);
    if (element == null) {
      return _refused('no element matches ${selector.$1}=${selector.$2}');
    }
    switch (action) {
      case 'tap':
        await _tap(element);
      case 'longPress':
        await _tap(element, hold: kLongPressTimeout, longPress: true);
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
    // The action's setState schedules a frame: capture the post-action node
    // only after it, so `act` never answers pre-action text or bounds.
    if (WidgetsBinding.instance.hasScheduledFrame) {
      await WidgetsBinding.instance.endOfFrame;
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
    // The same walk the capture runs, so every id `query` reports is
    // addressable here: marker ids, row-scoped ids and the overlay entry /
    // leaf ids.
    return ZfaXrayElementCapture.elementFor(
      root(),
      contractId: kind == 'contractId' ? value : null,
      semanticsLabel: kind == 'semanticsLabel' ? value : null,
    );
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

  // ---------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------

  /// The point an action dispatches at: the center of [element]'s nearest
  /// interactive descendant, or of [element] itself when it has none.
  ///
  /// A marker commonly spans a whole row while the gesture handler is a
  /// small child on one side, so the marker's own center can land on empty
  /// space.
  Offset _actionPoint(
    Element element, {
    bool drag = false,
    bool longPress = false,
  }) => _centerOf(
    _interactiveDescendantOf(element, drag: drag, longPress: longPress) ??
        element,
  );

  /// The nearest descendant of [element] that handles the gesture.
  Element? _interactiveDescendantOf(
    Element element, {
    required bool drag,
    required bool longPress,
  }) {
    bool handles(Widget widget) {
      if (widget is GestureDetector) {
        if (drag) {
          return widget.onHorizontalDragUpdate != null ||
              widget.onVerticalDragUpdate != null;
        }
        return longPress ? widget.onLongPress != null : widget.onTap != null;
      }
      if (widget is Semantics) {
        final properties = widget.properties;
        if (drag) {
          return properties.onIncrease != null ||
              properties.onDecrease != null ||
              properties.onScrollLeft != null ||
              properties.onScrollRight != null ||
              properties.onScrollUp != null ||
              properties.onScrollDown != null;
        }
        return longPress
            ? properties.onLongPress != null
            : properties.onTap != null;
      }
      return false;
    }

    Element? found;
    void visit(Element current) {
      if (found != null || !current.debugIsActive) return;
      if (handles(current.widget)) {
        found = current;
        return;
      }
      current.visitChildren(visit);
    }

    visit(element);
    return found;
  }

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

  /// Dispatches [event] through the framework's gesture pipeline.
  ///
  /// `GestureBinding.handlePointerEvent` is the public entry point, but a live
  /// test binding (`LiveTestWidgetsFlutterBinding`, which every integration
  /// test runs under) overrides it: a default device-source event is routed
  /// to that binding's `deviceEventDispatcher` (the tester's finder hints)
  /// instead of the gesture arena. A synthetic tap sent that way therefore
  /// never fires on a real device, while `tester.tap` — dispatched as a test
  /// event — does. Hit-testing here and handing the event to every
  /// [HitTestTarget] in the path (the binding's own entry routes the pointer
  /// and closes/sweeps the arena) reaches the same recognizers as
  /// `tester.tap`, on every binding: headless, live, and production.
  void _dispatch(PointerEvent event) {
    final binding = GestureBinding.instance;
    final hitTestResult = _hitTestFor(event, binding);
    if (hitTestResult == null) return;
    WidgetsBinding.instance.mouseTracker.updateWithEvent(
      event,
      event is PointerMoveEvent ? null : hitTestResult,
    );
    for (final entry in hitTestResult.path) {
      try {
        entry.target.handleEvent(event.transformed(entry.transform), entry);
      } on Exception catch (exception, stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: exception,
            stack: stack,
            library: 'zuraffa xray',
            context: ErrorDescription(
              'while dispatching an X-Ray pointer event',
            ),
          ),
        );
      }
    }
  }

  /// The hit-test path [event] belongs to.
  ///
  /// Mirrors `GestureBinding.handlePointerEvent`: a down (or signal/hover)
  /// event is hit-tested and cached on its pointer, and the move/up events
  /// that follow reuse that same path.
  HitTestResult? _hitTestFor(PointerEvent event, GestureBinding binding) {
    if (event is PointerDownEvent ||
        event is PointerSignalEvent ||
        event is PointerHoverEvent ||
        event is PointerPanZoomStartEvent) {
      final result = HitTestResult();
      binding.hitTestInView(result, event.position, event.viewId);
      if (event is PointerDownEvent || event is PointerPanZoomStartEvent) {
        _hitTests[event.pointer] = result;
      }
      return result;
    }
    if (event is PointerUpEvent ||
        event is PointerCancelEvent ||
        event is PointerPanZoomEndEvent) {
      return _hitTests.remove(event.pointer);
    }
    if (event.down || event is PointerPanZoomUpdateEvent) {
      return _hitTests[event.pointer];
    }
    return null;
  }

  Future<void> _tap(
    Element element, {
    Duration hold = Duration.zero,
    bool longPress = false,
  }) async {
    final position = _actionPoint(element, longPress: longPress);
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
    final start = _actionPoint(element, drag: true);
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
    // The addressed subtree wins: two open selects (or a page label that
    // repeats an option) make a global last-match tap ambiguous. The global
    // match stays as the fallback for an option in an overlay the target
    // cannot reach.
    final target = _findByText(option, within: element) ?? _findByText(option);
    if (target == null) {
      return _refused(
        'no rendered option "$option" — open the select overlay first',
      );
    }
    await _tap(target);
    return null;
  }

  /// The last element in paint order whose text is [text], under [within]
  /// when given and in the whole app otherwise.
  ///
  /// Last, not first: an overlay option paints above the closed select's
  /// selected label, which repeats the same text.
  Element? _findByText(String text, {Element? within}) {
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

    visit(within ?? _root);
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
    // One capture per 100 ms: a full element walk at 60 Hz is superlinear in
    // tree size and buys no E2E latency a driver can observe.
    const interval = Duration(milliseconds: 100);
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

  /// Waits for the frame scheduler to go idle after an async action.
  ///
  /// An async action commonly schedules its rebuild from a microtask after
  /// the future that started it completes, so a single observation can catch
  /// a momentary gap between two frames. The scheduler must stay quiet for
  /// two consecutive polls before this answers `ok`, which makes the result
  /// mean "settled", not "between two frames".
  ///
  /// A continuously animating surface (a progress indicator, a blinking
  /// cursor) never settles by design: the request's `timeoutMs` (5000 by
  /// default) bounds the wait and a refusal names the timeout instead of
  /// hanging the driver.
  Future<Map<String, Object?>> _waitIdle(Map<String, Object?> request) async {
    final timeout = Duration(
      milliseconds: (request['timeoutMs'] as num?)?.toInt() ?? 5000,
    );
    const interval = Duration(milliseconds: 50);
    final attempts = timeout.inMilliseconds ~/ interval.inMilliseconds;
    final binding = WidgetsBinding.instance;
    var quietPolls = 0;
    for (var attempt = 0; attempt <= attempts; attempt++) {
      if (binding.hasScheduledFrame) {
        quietPolls = 0;
      } else {
        quietPolls++;
        if (quietPolls >= 2) {
          return <String, Object?>{'ok': true, 'action': 'waitIdle'};
        }
      }
      if (attempt == attempts) break;
      await Future<void>.delayed(interval);
    }
    return _refused(
      'timed out after ${timeout.inMilliseconds}ms waiting for the frame '
      'scheduler to go idle',
    );
  }

  static Map<String, Object?> _refused(String message) => <String, Object?>{
    'ok': false,
    'error': message,
  };
}
