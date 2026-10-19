import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'features/puzzle_jalur/data/rail_rush_progress_store.dart';
import 'shared/state/demo_state.dart';

const _recordingMode = bool.fromEnvironment('RECORDING_MODE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final railRushStore = RailRushProgressStore();
  final railRushProgress = await railRushStore.load();
  runApp(
    ProviderScope(
      overrides: [
        railRushProgressStoreProvider.overrideWithValue(railRushStore),
        initialRailRushProgressProvider.overrideWithValue(railRushProgress),
      ],
      child: const JelajahApp(recordingMode: _recordingMode),
    ),
  );
}
