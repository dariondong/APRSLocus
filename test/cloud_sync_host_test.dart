import 'package:aprslocus/domain/repositories/cloud_sync_repository.dart';
import 'package:aprslocus/domain/services/cloud_sync_host.dart';
import 'package:aprslocus/app/services/cloud_sync_service.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/cloud_sync.dart';
import 'package:aprslocus/ui/scenes/backup/sync_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fakes/fake_secure_key_value_store.dart';

class FakeCloudSyncHost implements CloudSyncHost {
  FakeCloudSyncHost({
    this.cloudSyncOn = true,
    this.server = 'sync.example.com',
    this.httpPort = 8080,
  });

  @override
  bool cloudSyncOn;

  @override
  String server;

  @override
  int httpPort;

  @override
  String myBaseCall = 'BG7LZQ';

  @override
  String myFullCall = 'BG7LZQ-7';

  @override
  final List<AprsMsg> messages = [];

  int saves = 0;
  int persists = 0;
  int notifies = 0;

  @override
  Future<void> saveMessages() async {
    saves++;
  }

  @override
  void onPersist() => persists++;

  @override
  void onNotify() => notifies++;
}

void main() {
  test('setters update state and call host persist/notify', () {
    final host = FakeCloudSyncHost();
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());
    var listened = 0;
    service.addListener(() => listened++);

    service.setSyncMode('auto');
    expect(service.syncMode, 'auto');
    expect(host.persists, 1);
    expect(host.notifies, 1);
    expect(listened, 1);

    service.setSyncMode('bogus');
    expect(service.syncMode, 'auto');
    expect(host.persists, 1);
    expect(host.notifies, 1);
    expect(listened, 1);

    service.setSyncAutoMinutes(15);
    expect(service.syncAutoMinutes, 15);
    expect(host.persists, 2);
    expect(host.notifies, 2);
    expect(listened, 2);

    service.setSyncAutoMinutes(7);
    expect(service.syncAutoMinutes, 15);
    expect(host.persists, 2);

    service.setSyncMessagesOn(false);
    expect(service.syncMessagesOn, isFalse);
    expect(host.persists, 3);
    expect(host.notifies, 3);
    expect(listened, 3);

    service.setSyncMessagesOn(false);
    expect(host.persists, 3);
    expect(host.notifies, 3);

    service.setSyncTracksOn(false);
    expect(service.syncTracksOn, isFalse);
    expect(host.persists, 4);
    expect(host.notifies, 4);
    expect(listened, 4);

    service.dispose();
  });

  test('host server and port drive syncBase and drop session on move', () {
    final host = FakeCloudSyncHost();
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());
    expect(service.syncBase, 'http://sync.example.com:8080');

    service.syncToken = 'tok';
    service.syncCall = 'BG7LZQ';
    service.syncMsgAt = 123;
    service.dropSyncSessionIfMoved('sync.example.com', 8080);
    expect(service.syncToken, 'tok');
    expect(host.persists, 0);
    expect(host.notifies, 0);

    service.dropSyncSessionIfMoved('old.example.com', 8080);
    expect(service.syncToken, isEmpty);
    expect(service.syncCall, isEmpty);
    expect(service.syncMsgAt, 0);
    expect(host.persists, 1);
    expect(host.notifies, 1);
    service.dispose();
  });

  test('disabled feature blocks login and sync', () async {
    final host = FakeCloudSyncHost(cloudSyncOn: false);
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());

    expect(await service.syncLogin(), 'disabled');
    expect(await service.syncNow(), 'disabled');
    await expectLater(
      service.syncState(),
      throwsA(
        isA<SyncException>().having((e) => e.code, 'code', 'disabled'),
      ),
    );
    service.dispose();
  });

  test('enabled feature reaches login validation without AppState', () async {
    final host = FakeCloudSyncHost();
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());

    expect(await service.syncLogin(), 'missing-account');
    expect(service.syncReady, isFalse);
    service.syncMode = 'manual';
    service.syncToken = 'tok';
    expect(service.syncReady, isTrue);
    expect(await service.syncPushMessages(), '');
    service.dispose();
  });

  test('dispose blocks further notifications and host callbacks', () {
    final host = FakeCloudSyncHost();
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());
    var listened = 0;
    service.addListener(() => listened++);

    service.dispose();
    expect(
      () => service.setSyncMode('auto'),
      returnsNormally,
    );
    expect(service.syncMode, 'auto');
    expect(host.persists, 0);
    expect(host.notifies, 0);
    expect(listened, 0);
  });

  testWidgets('CloudSyncCards renders from CloudSyncService provider', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final host = FakeCloudSyncHost();
    final service = CloudSyncService(host: host, credentials: inMemoryCredentialStore());

    await tester.pumpWidget(
      ListenableProvider<CloudSyncRepository>.value(
        value: service,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(
            body: SingleChildScrollView(child: CloudSyncCards()),
          ),
        ),
      ),
    );

    expect(find.byType(CloudSyncCards), findsOneWidget);
    expect(find.text(l10n.syncTitle), findsOneWidget);
    expect(find.text(l10n.syncEveryMin('5')), findsNothing);

    service.setSyncMode('auto');
    await tester.pump();
    expect(find.text(l10n.syncEveryMin('5')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    service.dispose();
  });
}
