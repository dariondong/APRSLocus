import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/theme.dart';
import '../theme/theme_backdrop.dart';
import 'entrance.dart';
import 'common_widgets.dart';
import 'smooth_scroll_controller.dart';
import '../../utils/ssid.dart';
import 'app_surface.dart';
import 'guide.dart';
import '../../domain/theme/theme_controller.dart';
import '../../domain/radio/icom/icom_lan_settings.dart';


String icomModelName(S s, WlanRadioModel m) =>
    m.nameKey == null ? m.displayName : s.modelCustomName;

String icomModelTab(S s, WlanRadioModel m) =>
    m.nameKey == null ? m.id : s.modelCustomName;

String icomModelDesc(S s, WlanRadioModel m) => switch (m.descKey) {
      'modelIc705Desc' => s.modelIc705Desc,
      'modelIc9700Desc' => s.modelIc9700Desc,
      'modelIc7610Desc' => s.modelIc7610Desc,
      'modelIc905Desc' => s.modelIc905Desc,
      _ => s.modelCustomDesc,
    };

String icomPhaseLabel(S s, String raw) {
  switch (raw) {
    case '未连接':
      return s.disconnected;
    case '正在打开端口…':
      return s.icomPhaseOpeningSockets;
    case '正在发现电台…':
      return s.icomPhaseDiscovering;
    case '正在登录电台…':
      return s.icomPhaseAuthenticating;
    case '正在协商音频流…':
      return s.icomPhaseNegotiating;
    case '正在打开数据流…':
      return s.icomPhaseOpeningStreams;
    case '已连接（等待音频）':
      return s.icomPhaseReady;
    case '已连接（接收中）':
      return s.icomPhaseReceiving;
    case '连接中断，正在重连…':
      return s.icomPhaseReconnect;
    case '连接失败':
      return s.icomPhaseFailed;
    case '当前平台不支持 IC-705 局域网直连':
      return s.icomPhaseUnsupported;
    default:
      return raw;
  }
}

class SettingsPageShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget body;

  final String? guideId;

  final List<String> sections;

  final String? initialSection;

  const SettingsPageShell({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.icon,
    required this.color,
    required this.body,
    this.guideId,
    this.sections = const [],
    this.initialSection,
  });

  @override
  State<SettingsPageShell> createState() => _SettingsPageShellState();
}

class _SettingsPageShellState extends State<SettingsPageShell> {
  final GlobalKey _bodyKey = GlobalKey();
  final _scroll = SmoothScrollController();
  String? _activeSection;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _activeSection = widget.initialSection ??
        (widget.sections.isNotEmpty ? widget.sections.first : null);
    _scrollInitial();
  }

  @override
  void didUpdateWidget(covariant SettingsPageShell old) {
    super.didUpdateWidget(old);
    if (_activeSection == null ||
        !widget.sections.contains(_activeSection)) {
      _activeSection = widget.initialSection ??
          (widget.sections.isNotEmpty ? widget.sections.first : null);
    }
    if (old.initialSection != widget.initialSection) {
      _activeSection = widget.initialSection ?? _activeSection;
      _scrollInitial();
    }
  }

  void _scrollInitial() {
    final t = widget.initialSection;
    if (t == null || t.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _jumpTo(t);
    });
  }

  void _jumpTo(String text) {
    if (mounted && _activeSection != text) {
      setState(() => _activeSection = text);
    }
    final root = _bodyKey.currentContext;
    if (root == null) return;
    BuildContext? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is Text && w.data == text) {
        found = e;
        return;
      }
      e.visitChildElements(visit);
    }

    root.visitChildElements(visit);
    final ctx = found;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: 0.06,
    );
  }

  Future<void> _showSections() async {
    final s = S.of(context);
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.7,
          ),
          child: MaterialSurface(
            radius: 24,
            topOnly: true,
            child: Material(
              color: C.sheetFill,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: C.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: Row(
                        children: [
                          Icon(Icons.toc_rounded,
                              size: 18, color: widget.color),
                          const SizedBox(width: 8),
                          Text(s.settingsContents,
                              style: ts(15, w: FontWeight.w800)),
                        ],
                      ),
                    ),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: 10),
                        children: [
                          for (final sec in widget.sections)
                            ListTile(
                              key: ValueKey('settings-jump-$sec'),
                              dense: true,
                              title: Text(
                                sec,
                                style: ts(
                                  13.5,
                                  w: _activeSection == sec
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  c: _activeSection == sec
                                      ? widget.color
                                      : C.slate,
                                ),
                              ),
                              trailing: _activeSection == sec
                                  ? Icon(Icons.check_rounded,
                                      size: 18, color: widget.color)
                                  : null,
                              onTap: () => Navigator.of(ctx).pop(sec),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (picked != null && mounted) _jumpTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final hasSub = widget.subtitle.isNotEmpty;
    final hasSec = widget.sections.isNotEmpty;
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          shape: Border(
            bottom: BorderSide(color: C.border.withValues(alpha: 0.55)),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.slate),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          actions: [
            if (hasSec)
              IconButton(
                key: const ValueKey('settings-toc'),
                tooltip: s.settingsContents,
                icon: Icon(Icons.toc_rounded, color: C.slate, size: 20),
                onPressed: _showSections,
              ),
            if (widget.guideId != null)
              GuideHelpButton(guideId: widget.guideId!),
          ],
          title: Row(
            children: [
              Icon(widget.icon, color: widget.color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: ts(16, w: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasSub) ...[
                      const SizedBox(height: 1),
                      Text(
                        widget.subtitle,
                        style: ts(10.5, c: C.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          16 + MediaQuery.of(context).viewPadding.bottom,
        ),
        child: KeyedSubtree(
          key: _bodyKey,
          child: StaggerColumn(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.guideId != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GuideTipCard(
                    guideId: widget.guideId!,
                    margin: EdgeInsets.zero,
                  ),
                ),
              widget.body,
            ],
          ),
        ),
      ),
    );
  }
}
class SettingsStateBuilder extends StatefulWidget {
  final Listenable state;
  final WidgetBuilder builder;
  final bool active;
  final Duration minInterval;

  const SettingsStateBuilder({
    super.key,
    required this.state,
    required this.builder,
    this.active = true,
    this.minInterval = const Duration(milliseconds: 80),
  });

  @override
  State<SettingsStateBuilder> createState() => _SettingsStateBuilderState();
}

class _SettingsStateBuilderState extends State<SettingsStateBuilder> {
  Timer? _timer;
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onState);
  }

  @override
  void didUpdateWidget(covariant SettingsStateBuilder old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      old.state.removeListener(_onState);
      widget.state.addListener(_onState);
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onState);
    _timer?.cancel();
    super.dispose();
  }

  void _onState() {
    if (!widget.active || !mounted || _pending) return;
    _pending = true;
    _timer?.cancel();
    _timer = Timer(widget.minInterval, () {
      _pending = false;
      if (!mounted || !widget.active) return;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

class SettingsInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final FocusNode? focusNode;
  final String? tip;

  final String? badge;

  final String? hint;

  final Widget? trailing;

  const SettingsInput(this.label, this.controller,
      {super.key,
      this.onChanged,
      this.onEditingComplete,
      this.focusNode,
      this.tip,
      this.hint,
      this.badge,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: Row(children: [
        Flexible(
          child: Row(children: [
            Flexible(
              child: Text(label,
                  style: ts(12, c: C.slate), overflow: TextOverflow.ellipsis),
            ),
            if (tip != null) ...[
              SizedBox(width: 4),
              Tooltip(
                message: tip,
                child: Icon(Icons.help_outline_rounded,
                    size: 14, color: C.greyLight),
              ),
            ],
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: C.orangeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge!,
                    style: ts(9, c: C.orange, w: FontWeight.w700)),
              ),
            ],
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.right,
            style: ts(13, w: FontWeight.w600),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              hintText: hint ?? S.of(context).inputTapHint,
              hintStyle: ts(12, c: C.greyLight, w: FontWeight.w400),
              filled: true,
              fillColor: C.controlFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: C.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: C.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: C.blue, width: 1.4),
              ),
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: trailing == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: trailing,
                    ),
            ),
          ),
        ),
      ]),
    );
    return tip != null ? Tooltip(message: tip!, child: row) : row;
  }
}

class SettingsChoice<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final String? tip;

  const SettingsChoice(this.label,
      {super.key,
      required this.value,
      required this.options,
      required this.labelOf,
      required this.onChanged,
      this.tip});

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: Row(children: [
        Flexible(
          child: Row(children: [
            Flexible(
              child: Text(label,
                  style: ts(12, c: C.slate), overflow: TextOverflow.ellipsis),
            ),
            if (tip != null) ...[
              const SizedBox(width: 4),
              Tooltip(
                message: tip,
                child: Icon(Icons.help_outline_rounded,
                    size: 14, color: C.greyLight),
              ),
            ],
          ]),
        ),
        const Spacer(),
        DropdownButton<T>(
          value: value,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(12),
          isDense: true,
          style: ts(13, w: FontWeight.w600, c: C.blue),
          icon: Icon(Icons.expand_more_rounded, size: 18, color: C.blue),
          items: [
            for (final o in options)
              DropdownMenuItem<T>(
                value: o,
                child: Text(labelOf(o), style: ts(13, w: FontWeight.w600)),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ]),
    );
    return tip != null ? Tooltip(message: tip!, child: row) : row;
  }
}

class SettingsSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? color;

  final bool enabled;

  const SettingsSwitch(this.label,
      {super.key,
      required this.value,
      required this.onChanged,
      this.color,
      this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: Row(children: [
        Expanded(
          child: Text(
            label,
            style: ts(12, c: enabled ? C.slate : C.greyLight),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeThumbColor: c,
          activeTrackColor: c.withValues(alpha: 0.25),
          inactiveThumbColor: C.grey,
          inactiveTrackColor: C.greyBg,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ]),
    );
  }
}

class SettingsMiniSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SettingsMiniSwitch(this.label,
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Text(
          label,
          style: ts(11, c: C.slate),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(width: 8),
      Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: C.green,
        activeTrackColor: C.green.withValues(alpha: 0.25),
        inactiveThumbColor: C.grey,
        inactiveTrackColor: C.greyBg,
      ),
    ]);
  }
}

class SettingsRow2 extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  const SettingsRow2(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
      child: LabelValueRow(
        label,
        value,
        labelStyle: ts(12, c: C.slate),
        valueStyle: ts(13, w: FontWeight.w600, c: valueColor),
      ),
    );
  }
}

class SettingsTxPick extends StatelessWidget {
  final String label;
  final bool checked;
  final bool enabled;
  final VoidCallback onTap;

  final IconData? icon;

  final bool multi;
  const SettingsTxPick(
    this.label, {
    super.key,
    required this.checked,
    required this.onTap,
    this.enabled = true,
    this.icon,
    this.multi = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled && (!checked || multi) ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
        child: Row(children: [
          Icon(
            multi
                ? (checked
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded)
                : (checked
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded),
            size: 18,
            color: !enabled ? C.greyLight : (checked ? C.orange : C.grey),
          ),
          if (icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon,
                size: 14,
                color: !enabled ? C.greyLight : (checked ? C.orange : C.grey)),
          ],
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: ts(12, c: enabled ? C.slate : C.greyLight),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (checked)
            Text(S.of(context).dataSourceTxBadge,
                style: ts(10, c: C.orange, w: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class SettingsNavRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? trailing;
  final VoidCallback onTap;
  const SettingsNavRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
        child: Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ts(12, c: C.slate, w: FontWeight.w600)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      style: ts(10, c: C.grey, h: 1.35),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            Text(trailing!, style: ts(11, c: C.grey)),
          ],
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, size: 18, color: C.greyLight),
        ]),
      ),
    );
  }
}

enum SettingsActionKind { primary, secondary, danger }

class SettingsActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final SettingsActionKind kind;
  final Color? color;
  final bool expand;

  const SettingsActionButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.kind = SettingsActionKind.primary,
    this.color,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ??
        (kind == SettingsActionKind.danger ? C.red : C.blue);
    final primary = kind != SettingsActionKind.secondary;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(12, w: FontWeight.w700),
          ),
        ),
      ],
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    final style = primary
        ? FilledButton.styleFrom(
            backgroundColor: c,
            foregroundColor: Colors.white,
            disabledBackgroundColor: C.greyBg,
            disabledForegroundColor: C.grey,
            shape: shape,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: c,
            disabledForegroundColor: C.grey,
            side: BorderSide(color: c.withValues(alpha: 0.45)),
            shape: shape,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          );
    final button = primary
        ? FilledButton(onPressed: onPressed, style: style, child: child)
        : OutlinedButton(onPressed: onPressed, style: style, child: child);
    return SizedBox(
      width: expand ? double.infinity : null,
      height: 38,
      child: button,
    );
  }
}

class SettingsInlineAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;

  const SettingsInlineAction({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.red;
    final style = TextButton.styleFrom(
      foregroundColor: c,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final child = Text(label, style: ts(12, w: FontWeight.w600));
    return icon == null
        ? TextButton(onPressed: onPressed, style: style, child: child)
        : TextButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 15),
            label: child,
            style: style,
          );
  }
}

class SettingsLinkEntry extends StatelessWidget {
  final String title;
  final String subtitle;

  final String status;
  final bool up;
  final bool on;
  final ValueChanged<bool> onToggle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  final bool enabled;

  final bool? txPos;
  final bool? txMsg;
  final VoidCallback? onTxPos;
  final VoidCallback? onTxMsg;

  const SettingsLinkEntry({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.up,
    required this.on,
    required this.onToggle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.enabled = true,
    this.txPos,
    this.txMsg,
    this.onTxPos,
    this.onTxMsg,
  });

  Widget _txDot(IconData glyph, bool on, VoidCallback? onTap, String tip,
      {bool boxed = false}) {
    return Tooltip(
      message: tip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(glyph, size: 12, color: on ? C.orange : C.greyLight),
            const SizedBox(width: 3),
            Icon(
              boxed
                  ? (on
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded)
                  : (on
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded),
              size: 16,
              color: on ? C.orange : C.greyLight,
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: C.border, width: 0.4))),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: !enabled ? 0.05 : (on ? 0.14 : 0.06)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                size: 18,
                color: !enabled ? C.greyLight : (on ? color : C.grey)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ts(13,
                        c: !enabled
                            ? C.greyLight
                            : (on ? C.slate : C.grey),
                        w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (status.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: up ? C.green : C.greyLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(status,
                          style: ts(10.5, c: up ? C.green : C.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                ],
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: ts(10, c: enabled ? C.greyLight : C.orange),
                      maxLines: enabled ? 1 : 2,
                      overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (txPos != null || txMsg != null) ...[
            const SizedBox(width: 6),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (txPos != null)
                  _txDot(Icons.my_location_rounded, txPos!, onTxPos,
                      S.of(context).txKindPosition,
                      boxed: true),
                if (txMsg != null)
                  _txDot(Icons.forum_rounded, txMsg!, onTxMsg,
                      S.of(context).messages),
              ],
            ),
          ],
          const SizedBox(width: 6),
          if (!enabled)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(Icons.lock_outline, size: 16, color: C.greyLight),
            )
          else
            Switch(
              value: on,
              onChanged: onToggle,
              activeThumbColor: color,
              activeTrackColor: color.withValues(alpha: 0.25),
              inactiveThumbColor: C.grey,
              inactiveTrackColor: C.greyBg,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          Icon(Icons.chevron_right_rounded, size: 18, color: C.greyLight),
        ]),
      ),
    );
  }
}

class SettingsHint extends StatelessWidget {
  final String text;
  final Color? color;
  final IconData icon;
  const SettingsHint(this.text,
      {super.key, this.color, this.icon = Icons.info_outline_rounded});

  @override
  Widget build(BuildContext context) {
    final c = color ?? C.slate;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: ts(11, c: c, h: 1.4)),
          ),
        ],
      ),
    );
  }
}

class SettingsFold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final bool open;
  final VoidCallback onToggle;

  final VoidCallback? onLongPress;
  final List<Widget> children;
  const SettingsFold({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    required this.open,
    required this.onToggle,
    this.onLongPress,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: onToggle,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: ts(13, c: color, w: FontWeight.w700)),
                    if (subtitle != null) ...[
                      SizedBox(height: 2),
                      Text(subtitle!,
                          style: ts(10, c: C.slate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              Icon(
                  open
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: C.grey,
                  size: 20),
            ]),
          ),
        ),
        SettingsExpandable(
          open: open,
          children: [
            Divider(height: 1, color: C.border),
            ...children,
          ],
        ),
      ]),
    );
  }
}

class SettingsExpandable extends StatefulWidget {
  final bool open;
  final List<Widget> children;

  final Duration duration;

  const SettingsExpandable({
    super.key,
    required this.open,
    required this.children,
    this.duration = const Duration(milliseconds: 200),
  });

  @override
  State<SettingsExpandable> createState() => _SettingsExpandableState();
}

class _SettingsExpandableState extends State<SettingsExpandable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.open ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(SettingsExpandable old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    if (widget.open) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _c,
      axis: Axis.vertical,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: _c,
        child: Column(children: widget.children),
      ),
    );
  }
}

class SettingsSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final List<Widget> children;
  const SettingsSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SectionCard(
        title: title,
        subtitle: subtitle,
        icon: icon,
        color: color,
        trailing: trailing,
        children: children,
      ),
    );
  }
}

class SettingsEntryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? desc;
  final List<Color> fallback;
  final String? slot;
  final VoidCallback onTap;

  const SettingsEntryTile({
    super.key,
    required this.icon,
    required this.title,
    this.desc,
    required this.fallback,
    this.slot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      width: 32,
      height: 32,
      decoration: C.accentDeco(radius: 8, fallback: fallback),
      child: slot == null
          ? Icon(icon, color: Colors.white, size: 17)
          : ThemeController.instance.buildSlotIcon(
              slot!,
              size: 17,
              color: Colors.white,
              fallbackIcon: icon,
            ),
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDeco(),
        child: Row(
          children: [
            iconBox,
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Text(
                title,
                style: ts(13, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            if (desc != null)
              Expanded(
                flex: 3,
                child: Text(
                  desc!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF98A2B8)),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: C.grey, size: 18),
          ],
        ),
      ),
    );
  }
}


Future<String?> showSsidPicker(
  BuildContext context, {
  required String current,
}) {
  final ctrl = TextEditingController(text: current);
  String? errorText;
  final done = showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final s = S.of(ctx);

        void pick(String v) => Navigator.of(ctx).pop(v);

        void submit() {
          final v = normalizeSsid(ctrl.text);
          if (v == null) {
            setModalState(() => errorText = s.ssidInvalid);
            return;
          }
          pick(v);
        }

        Widget chip(String label, String value) {
          final sel = current == value;
          return GestureDetector(
            onTap: () => pick(value),
            child: Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: sel ? C.blue : C.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sel ? C.blue : C.border),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: ts(
                  13,
                  c: sel ? Colors.white : C.slate,
                  w: sel ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }

        return Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: MaterialSurface(
            radius: 24,
            topOnly: true,
            child: Container(
              decoration: BoxDecoration(
                color: C.sheetFill,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: C.greyLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(s.chooseSsidSuffix, style: ts(16, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    s.ssidDescShort,
                    style: ts(11, c: C.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      chip(s.none, ''),
                      for (int i = 1; i <= 15; i++) chip('-$i', '$i'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: false,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp('[0-9A-Za-z]')),
                            LengthLimitingTextInputFormatter(2),
                          ],
                          style: ts(14, w: FontWeight.w700),
                          decoration: InputDecoration(
                            labelText: s.ssidCustom,
                            hintText: s.ssidCustomHint,
                            hintStyle: ts(11, c: C.greyLight),
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: C.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: C.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: C.blue, width: 1.5),
                            ),
                          ),
                          onChanged: (_) {
                            if (errorText != null) setModalState(() => errorText = null);
                          },
                          onSubmitted: (_) => submit(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: submit,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 13),
                          decoration: BoxDecoration(
                            color: C.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            s.ssidUse,
                            style: ts(13, c: Colors.white, w: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        errorText!,
                        style: ts(11, c: C.red, h: 1.35),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  return done.whenComplete(ctrl.dispose);
}
