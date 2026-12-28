import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';
// WORKAROUND(zfa-toast-barrel-export): https://github.com/arrrrny/zuraffa_ui/issues/448 — .workarounds/zfa-toast-barrel-export/workaround.md
// WORKAROUND(arrrrny/zuraffa_ui#448): ZfaToast is omitted from zuraffa_ui.dart.
import 'package:zuraffa_ui/zfa.dart' show ZfaToast;

/// Interactive demo exercising the certified skin-lane shell, theme, audit bus,
/// violation chrome, and action/input/overlay components (REQ-01 & REQ-02).
class CertifiedShellDemoApp extends StatefulWidget {
  const CertifiedShellDemoApp({
    super.key,
    this.kit,
    this.initialDark = false,
  });

  final SkinContractKit? kit;
  final bool initialDark;

  @override
  State<CertifiedShellDemoApp> createState() => _CertifiedShellDemoAppState();
}

class _CertifiedShellDemoAppState extends State<CertifiedShellDemoApp> {
  late final SkinContractKit _kit = widget.kit ?? SkinContractKit();
  late bool _isDark = widget.initialDark;

  @override
  void dispose() {
    if (widget.kit == null) {
      _kit.bus.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ZuraffaApp(
      title: 'Zuraffa UI Certified Shell Demo',
      theme: ZfaThemeData(brightness: Brightness.light),
      darkTheme: ZfaThemeData(brightness: Brightness.dark),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      auditBus: _kit.bus,
      home: CertifiedShellHome(
        bus: _kit.bus,
        isDark: _isDark,
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

/// Home screen inside [CertifiedShellDemoApp] showcasing [ZfaCard], [ZfaInput],
/// all [ZfaButtonVariant] / [ZfaButtonSize] options, [ZfaDialog], [ZfaSheet],
/// [ZfaToaster], and [ZfaAuditBus] violation reporting.
class CertifiedShellHome extends StatefulWidget {
  const CertifiedShellHome({
    super.key,
    required this.bus,
    required this.isDark,
    required this.onToggleTheme,
  });

  final ZfaAuditBus bus;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<CertifiedShellHome> createState() => _CertifiedShellHomeState();
}

class _CertifiedShellHomeState extends State<CertifiedShellHome> {
  final TextEditingController _inputController = TextEditingController();
  String _typedValue = '';
  String _lastAction = 'none';
  int _violationSeq = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBrightness = ZfaTheme.of(context).brightness;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ZfaCard(
          title: Text('Certified Shell (${activeBrightness.name})'),
          description: const Text(
            'REQ-01 & REQ-02: ZuraffaApp, ZfaAuditBus, ZfaViolationChrome, '
            'and certified components.',
          ),
          footer: Text('Last action: $_lastAction | Input: $_typedValue'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ZfaInput(
                controller: _inputController,
                placeholder: const Text('Type a certified value'),
                onChanged: (value) => setState(() => _typedValue = value),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final variant in ZfaButtonVariant.values)
                    ZfaButton.raw(
                      variant: variant,
                      size: ZfaButtonSize.sm,
                      onPressed: () => setState(
                        () => _lastAction = 'variant:${variant.name}',
                      ),
                      child: Text(variant.name),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final size in ZfaButtonSize.values)
                    ZfaButton.outline(
                      size: size,
                      onPressed: () =>
                          setState(() => _lastAction = 'size:${size.name}'),
                      child: Text(size.name),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ZfaButton(
                    onPressed: widget.onToggleTheme,
                    child: Text(widget.isDark ? 'Light Theme' : 'Dark Theme'),
                  ),
                  ZfaButton.destructive(
                    onPressed: () {
                      _violationSeq++;
                      widget.bus.report(
                        ZfaContractViolation(
                          code: 'demo.violation',
                          message: 'Demo violation #$_violationSeq',
                        ),
                      );
                      setState(
                        () => _lastAction = 'violation:$_violationSeq',
                      );
                    },
                    child: const Text('Emit Violation'),
                  ),
                  ZfaButton.secondary(
                    onPressed: () {
                      widget.bus.clear();
                      setState(() => _lastAction = 'cleared');
                    },
                    child: const Text('Clear Violations'),
                  ),
                  ZfaButton.outline(
                    onPressed: () async {
                      final result = await ZfaDialog.show<String>(
                        context,
                        routeSettings: const RouteSettings(
                          name: '/certified-dialog',
                        ),
                        title: const Text('Certified Dialog'),
                        description: const Text('Opened via ZfaDialog.show.'),
                        actions: [
                          ZfaButton(
                            onPressed: () =>
                                Navigator.of(context).pop('dialog-ok'),
                            child: const Text('Confirm'),
                          ),
                        ],
                      );
                      if (mounted && result != null) {
                        setState(() => _lastAction = result);
                      }
                    },
                    child: const Text('Open Dialog'),
                  ),
                  ZfaButton.ghost(
                    onPressed: () async {
                      final result = await ZfaSheet.show<String>(
                        context,
                        routeSettings: const RouteSettings(
                          name: '/certified-sheet',
                        ),
                        title: const Text('Certified Sheet'),
                        description: const Text('Opened via ZfaSheet.show.'),
                        actions: [
                          ZfaButton(
                            onPressed: () =>
                                Navigator.of(context).pop('sheet-ok'),
                            child: const Text('Apply'),
                          ),
                        ],
                      );
                      if (mounted && result != null) {
                        setState(() => _lastAction = result);
                      }
                    },
                    child: const Text('Open Sheet'),
                  ),
                  ZfaButton.link(
                    onPressed: () {
                      final ZfaToasterState toaster = ZfaToaster.of(context);
                      toaster.show(
                        ZfaToast(
                          id: 'demo-toast',
                          title: const Text('Certified Toast'),
                          description: const Text(
                            'Shown through ZfaToasterState.',
                          ),
                          action: ZfaButton.outline(
                            size: ZfaButtonSize.sm,
                            onPressed: toaster.hide,
                            child: const Text('Dismiss'),
                          ),
                        ),
                      );
                      setState(() => _lastAction = 'toast-shown');
                    },
                    child: const Text('Show Toast'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
