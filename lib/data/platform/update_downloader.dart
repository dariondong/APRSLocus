import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../network/pinned_http.dart';
import '../../state.dart';
import 'update_installer.dart';

class UpdateDownloader extends ChangeNotifier {
  UpdateDownloader._();

  static final UpdateDownloader instance = UpdateDownloader._();

  AppState? _state;

  void bind(AppState st) => _state ??= st;

  String? tag;

  String? path;

  String? publicPath;

  String? publicName;

  int size = 0;

  String? doneTag;

  double progress = 0;

  int received = 0;
  int total = 0;

  String statusText = '';

  String? error;

  bool get running => tag != null;

  int doneSeq = 0;

  int _runSeq = 0;
  HttpClient? _client;

  Future<void> start({
    required String url,
    required String fileName,
    required String versionTag,
    required Future<Directory> Function() dirProvider,
    List<String> notes = const [],
  }) async {
    if (running) return;
    final seq = ++_runSeq;
    tag = versionTag;
    path = null;
    publicPath = null;
    publicName = null;
    size = 0;
    doneTag = null;
    error = null;
    progress = 0;
    received = 0;
    total = 0;
    final l = _state?.l10n;
    statusText = l?.connectingEllipsis ?? '';
    _notify();
    _notifyBar();
    try {
      final dir = await dirProvider();
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File('${dir.path}/$fileName');
      final part = File('${file.path}.part');

      final client = HttpClient(context: pinnedContextFor(url))
        ..connectionTimeout = const Duration(seconds: 30);
      _client = client;
      final req = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 30));
      final resp = await req.close().timeout(const Duration(seconds: 120));
      if (resp.statusCode != 200) {
        throw Exception(l?.downloadHttpError(resp.statusCode) ??
            'HTTP ${resp.statusCode}');
      }
      total = resp.contentLength;

      final sink = part.openWrite();
      var lastBarAt = DateTime.fromMillisecondsSinceEpoch(0);
      await for (final chunk in resp) {
        sink.add(chunk);
        received += chunk.length;
        if (seq != _runSeq) {
          await sink.flush();
          await sink.close();
          try {
            if (await part.exists()) await part.delete();
          } catch (_) {}
          return;
        }
        if (total > 0) progress = received / total;
        final now = DateTime.now();
        if (now.difference(lastBarAt).inMilliseconds >= 250) {
          lastBarAt = now;
          _notifyBar();
        }
        statusText = _state?.l10n.downloadedBytes(
                _fmt(received), _fmt(total > 0 ? total : received)) ??
            '';
        _notify();
      }
      await sink.flush();
      await sink.close();
      client.close();
      _client = null;

      if (await part.exists()) await part.rename(file.path);
      size = received;
      publicName = fileName;
      publicPath = file.path;
      path = file.path;

      if (defaultTargetPlatform == TargetPlatform.android) {
        final trust = await UpdateInstaller.verify(file.path);
        if (trust != ApkTrust.ok) {
          try {
            if (await file.exists()) await file.delete();
          } catch (_) {}
          path = null;
          publicPath = null;
          publicName = null;
          tag = null;
          error = trust == ApkTrust.mismatch
              ? (l?.updatePkgSigBad ?? 'signature mismatch')
              : (l?.updatePkgSigUnknown ?? 'cannot verify');
          statusText = error!;
          _notify();
          _notifyBar();
          return;
        }
        final pub = await UpdateInstaller.publish(file.path, fileName);
        if (pub != null && pub.startsWith('Download/')) {
          publicPath = pub;
          try {
            if (await file.exists()) await file.delete();
          } catch (_) {}
          path = null;
        } else if (pub != null && pub != file.path) {
          try {
            final stray = File(pub);
            if (await stray.exists()) await stray.delete();
          } catch (_) {}
          publicPath = file.path;
        }
      }
      _state?.rememberUpdatePackage(
        tag: versionTag,
        name: publicName ?? fileName,
        path: path ?? '',
        size: size,
        notes: notes,
      );

      doneTag = versionTag;
      tag = null;
      progress = 1;
      statusText = _state?.l10n.downloadComplete ?? 'ok';
      doneSeq++;
      _notify();
      _notifyBar();
    } catch (e) {
      _client?.close();
      _client = null;
      tag = null;
      error = e.toString().replaceFirst('Exception: ', '');
      statusText =
          '${_state?.l10n.downloadFailed ?? 'failed'}: $error';
      _notify();
      _notifyBar();
    }
  }

  void cancel() {
    if (!running) return;
    _runSeq++;
    _client?.close();
    _client = null;
    tag = null;
    progress = 0;
    received = 0;
    total = 0;
    statusText = _state?.l10n.downloadCanceled ?? '';
    _notify();
    _notifyBar();
  }

  void clearDoneNotice() {
    if (doneSeq == 0) return;
    final st = _state;
    if (st == null) return;
    if (st.notifExtra.isEmpty) return;
    st.setNotifExtra('');
  }

  void _notify() {
    notifyListeners();
  }

  void _notifyBar() {
    final st = _state;
    if (st == null) return;
    final l = st.l10n;
    if (running) {
      final pct = total > 0 ? (progress * 100).clamp(0, 100).toStringAsFixed(0) : '…';
      st.setNotifExtra(l.notifUpdateDownload(tag ?? '', pct));
    } else if (error != null) {
      st.setNotifExtra(l.notifUpdateFailed);
    } else if (doneTag != null) {
      st.setNotifExtra(l.notifUpdateReady);
    } else {
      st.setNotifExtra('');
    }
  }

  static String _fmt(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '$bytes B';
  }
}
