import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:url_launcher/url_launcher.dart';

import '../theme/theme.dart';
import 'web_embed.dart';

class MarkdownView extends StatelessWidget {
  final String data;

  final String? baseUrl;

  const MarkdownView(this.data, {super.key, this.baseUrl});

  static final RegExp _videoLine = RegExp(r'^@video\s+(\S+)\s*$');

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    final buf = StringBuffer();
    void flush() {
      final src = buf.toString();
      buf.clear();
      if (src.trim().isEmpty) return;
      final nodes = md.Document(extensionSet: md.ExtensionSet.gitHubFlavored)
          .parse(src);
      children.addAll(_blocks(context, nodes));
    }

    for (final line in data.split('\n')) {
      final m = _videoLine.firstMatch(line.trim());
      if (m != null) {
        flush();
        children.add(_Embed(m.group(1)!));
        children.add(const SizedBox(height: 12));
      } else {
        buf.writeln(line);
      }
    }
    flush();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }


  List<Widget> _blocks(BuildContext context, List<md.Node> nodes) {
    final out = <Widget>[];
    for (final n in nodes) {
      final w = _block(context, n);
      if (w != null) out.add(w);
    }
    return out;
  }

  Widget? _block(BuildContext context, md.Node node) {
    if (node is! md.Element) {
      final t = node.textContent.trim();
      return t.isEmpty ? null : _para(context, [node]);
    }
    switch (node.tag) {
      case 'h1':
      case 'h2':
      case 'h3':
      case 'h4':
      case 'h5':
      case 'h6':
        final level = int.parse(node.tag.substring(1));
        final size = switch (level) {
          1 => 18.0,
          2 => 16.0,
          3 => 14.5,
          _ => 13.5,
        };
        return Padding(
          padding: EdgeInsets.only(top: level == 1 ? 2 : 12, bottom: 6),
          child: _rich(context, node.children ?? const [],
              ts(size, w: FontWeight.w800, h: 1.35)),
        );
      case 'p':
        return _para(context, node.children ?? const []);
      case 'ul':
      case 'ol':
        final start =
            int.tryParse(node.attributes['start'] ?? '') ?? 1;
        return Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _listItems(context, node, node.tag == 'ol', start, 0),
          ),
        );
      case 'blockquote':
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(10, 2, 0, 2),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: C.blue.withValues(alpha: 0.45), width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _blocks(context, node.children ?? const []),
          ),
        );
      case 'pre':
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: C.border),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(node.textContent.trimRight(), style: mono(11.5, c: C.ink)),
          ),
        );
      case 'hr':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Divider(height: 1, color: C.border),
        );
      case 'table':
        return _table(context, node);
      case 'img':
        return _image(context, node);
      default:
        final kids = node.children;
        if (kids == null || kids.isEmpty) return null;
        return _para(context, kids);
    }
  }

  Widget _para(BuildContext context, List<md.Node> kids) {
    if (kids.every((k) => k.textContent.trim().isEmpty)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: _rich(context, kids, ts(12.5, c: C.slate, h: 1.6)),
    );
  }

  List<Widget> _listItems(BuildContext context, md.Element list, bool ordered,
      int start, int depth) {
    final out = <Widget>[];
    var n = start;
    for (final child in list.children ?? const <md.Node>[]) {
      if (child is! md.Element || child.tag != 'li') continue;
      final kids = child.children ?? const <md.Node>[];
      final inline = <md.Node>[];
      final nested = <md.Element>[];
      for (final k in kids) {
        if (k is md.Element && (k.tag == 'ul' || k.tag == 'ol')) {
          nested.add(k);
        } else {
          inline.add(k);
        }
      }
      final marker = ordered ? '$n.' : '•';
      out.add(Padding(
        padding: EdgeInsets.only(left: depth * 14.0, top: 2, bottom: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              child: Text(marker,
                  style: ts(12.5, c: C.grey, w: FontWeight.w600, h: 1.6)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (inline.isNotEmpty)
                    _rich(context, inline, ts(12.5, c: C.slate, h: 1.6)),
                  for (final nn in nested)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _listItems(
                            context,
                            nn,
                            nn.tag == 'ol',
                            int.tryParse(nn.attributes['start'] ?? '') ?? 1,
                            depth + 1),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ));
      n++;
    }
    return out;
  }

  Widget _table(BuildContext context, md.Element table) {
    final rows = <md.Element>[];
    for (final sec in table.children ?? const <md.Node>[]) {
      if (sec is md.Element && (sec.tag == 'thead' || sec.tag == 'tbody')) {
        for (final tr in sec.children ?? const <md.Node>[]) {
          if (tr is md.Element && tr.tag == 'tr') rows.add(tr);
        }
      } else if (sec is md.Element && sec.tag == 'tr') {
        rows.add(sec);
      }
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    final body = <TableRow>[];
    for (var r = 0; r < rows.length; r++) {
      final cells = <TableCell>[];
      for (final c in rows[r].children ?? const <md.Node>[]) {
        if (c is! md.Element || (c.tag != 'th' && c.tag != 'td')) continue;
        final head = c.tag == 'th' || r == 0;
        cells.add(TableCell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: _rich(
              context,
              c.children ?? const [],
              ts(11.5,
                  c: head ? C.ink : C.slate,
                  w: head ? FontWeight.w700 : FontWeight.w500,
                  h: 1.4),
            ),
          ),
        ));
      }
      if (cells.isEmpty) continue;
      body.add(TableRow(
        decoration: r == 0
            ? BoxDecoration(color: C.bgSoft)
            : null,
        children: cells,
      ));
    }
    if (body.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: C.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: LayoutBuilder(
            builder: (ctx, cons) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: cons.maxWidth),
                child: Table(
                  border: TableBorder.symmetric(
                    inside: BorderSide(color: C.border, width: 0.6),
                  ),
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: body,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _image(BuildContext context, md.Element el) {
    final src = _abs(el.attributes['src'] ?? '');
    final alt = el.attributes['alt'] ?? '';
    if (src.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          src,
          fit: BoxFit.cover,
          height: null,
          errorBuilder: (_, _, _) => Container(
            padding: const EdgeInsets.all(10),
            color: C.bgSoft,
            child: Text('🖼 $alt'.trim(),
                style: ts(11, c: C.grey, h: 1.4)),
          ),
          loadingBuilder: (_, child, progress) => progress == null
              ? child
              : Container(
                  height: 80,
                  alignment: Alignment.center,
                  color: C.bgSoft,
                  child: const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
        ),
      ),
    );
  }


  Widget _rich(BuildContext context, List<md.Node> kids, TextStyle base) =>
      Text.rich(TextSpan(children: _spans(context, kids, base)));

  List<InlineSpan> _spans(
      BuildContext context, List<md.Node> nodes, TextStyle style) {
    final out = <InlineSpan>[];
    for (final n in nodes) {
      if (n is md.Text) {
        out.add(TextSpan(text: n.text, style: style));
        continue;
      }
      if (n is! md.Element) {
        final t = n.textContent;
        if (t.isNotEmpty) out.add(TextSpan(text: t, style: style));
        continue;
      }
      switch (n.tag) {
        case 'strong':
          out.addAll(_spans(context, n.children ?? const [],
              style.copyWith(fontWeight: FontWeight.w800)));
        case 'em':
          out.addAll(_spans(context, n.children ?? const [],
              style.copyWith(fontStyle: FontStyle.italic)));
        case 'del':
          out.addAll(_spans(context, n.children ?? const [],
              style.copyWith(decoration: TextDecoration.lineThrough)));
        case 'code':
          out.addAll(_spans(context, n.children ?? const [],
              mono(11.5, c: C.ink).copyWith(
                  backgroundColor: C.bgSoft)));
        case 'a':
          final url = _abs(n.attributes['href'] ?? '');
          final label = n.textContent;
          if (url.isEmpty) {
            out.add(TextSpan(text: label, style: style));
          } else {
            out.add(WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () => openExternal(context, url),
                child: Text(label,
                    style: style.copyWith(
                      color: C.blue,
                      decoration: TextDecoration.underline,
                      decorationColor: C.blue,
                    )),
              ),
            ));
          }
        case 'br':
          out.add(const TextSpan(text: '\n'));
        case 'img':
          final src = _abs(n.attributes['src'] ?? '');
          final alt = n.attributes['alt'] ?? '';
          if (src.isEmpty) {
            out.add(TextSpan(text: alt, style: style));
          } else {
            out.add(WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Image.network(
                src,
                height: 16,
                errorBuilder: (_, _, _) => Text(alt, style: style),
              ),
            ));
          }
        case 'input':
          final checked = n.attributes.containsKey('checked');
          out.add(TextSpan(text: checked ? '☑ ' : '☐ ', style: style));
        default:
          out.addAll(_spans(context, n.children ?? const [], style));
      }
    }
    return out;
  }

  String _abs(String url) {
    if (url.isEmpty) return '';
    if (url.contains('://')) return url;
    final base = baseUrl;
    if (base == null || base.isEmpty) return url;
    if (url.startsWith('/')) return '$base$url';
    if (url.startsWith('#')) return '';
    return '$base/$url';
  }
}

Future<void> openExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(url), behavior: SnackBarBehavior.floating),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(url), behavior: SnackBarBehavior.floating),
      );
    }
  }
}

class EmbedSize {
  final double width;
  final double height;
  const EmbedSize(this.width, this.height);
}

const double kEmbedVideoW = 16, kEmbedVideoH = 9;

const double kEmbedAudioW = 330, kEmbedAudioH = 86;

const double kEmbedOaH = 148;

const double kEmbedMaxW = 560;

EmbedSize embedSize(String url, double avail) {
  final u = url.toLowerCase();
  final width = math.min(avail, kEmbedMaxW);
  if (u.contains('aprsnet.cn/oa/embed')) return EmbedSize(width, kEmbedOaH);
  final audio = u.contains('music.163.com/outchain/player');
  final rw = audio ? kEmbedAudioW : kEmbedVideoW;
  final rh = audio ? kEmbedAudioH : kEmbedVideoH;
  return EmbedSize(width, (width * rh / rw).clamp(72.0, 420.0));
}

class _Embed extends StatelessWidget {
  final String url;
  const _Embed(this.url);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final avail = c.maxWidth.isFinite && c.maxWidth > 0 ? c.maxWidth : 320.0;
      final s = embedSize(url, avail);
      return Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: s.width,
          child: WebEmbed(url: url, height: s.height),
        ),
      );
    });
  }
}
