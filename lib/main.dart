import 'package:flutter/widgets.dart';
import 'app/bootstrap.dart';
import 'features/puzzle_jalur/data/rail_rush_progress_store.dart';
import 'shared/state/demo_persistence.dart';

const _recordingMode = bool.fromEnvironment('RECORDING_MODE');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final railRushStore = RailRushProgressStore();
  final demoStore = SharedPreferencesDemoProgressStore();
  runApp(
    JelajahBootstrap(
      recordingMode: _recordingMode,
      railRushStore: railRushStore,
      demoStore: demoStore,
    ),
  );
}
