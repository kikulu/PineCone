import 'package:flutter/material.dart';

import 'app.dart';
import 'data/ledger_repository.dart';
import 'state/ledger_store.dart';
import 'state/ui_prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LedgerStore(LocalLedgerRepository());
  final prefs = UiPrefs();
  await Future.wait([store.load(), prefs.load()]);
  runApp(LifeLedgerApp(store: store, prefs: prefs));
}
