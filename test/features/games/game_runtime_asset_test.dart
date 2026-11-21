import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('gameplay sprites stay within the runtime decode budget', () async {
    const assets = <String, int>{
      'assets/images/games/train_runner/v3/skins/rail_clinic.webp': 512,
      'assets/images/games/train_runner/v3/skins/cc206_vintage.webp': 512,
      'assets/images/games/train_runner/v3/skins/cc206_black.webp': 512,
      'assets/images/games/train_runner/v3/skins/cc300.webp': 512,
      'assets/images/games/train_runner/v3/skins/krl.webp': 512,
      'assets/images/games/train_runner/v3/skins/lrt_jabodebek.webp': 512,
      'assets/images/games/train_runner/v4/ground_barrier.webp': 512,
      'assets/images/games/train_runner/v4/overhead_barrier.webp': 512,
      'assets/images/games/train_runner/v4/rail_ballast_texture.webp': 1024,
      'assets/images/games/puzzle_jalur/v2/rail_rush_locomotive.webp': 512,
    };
    var compressedBytes = 0;

    for (final entry in assets.entries) {
      final data = await rootBundle.load(entry.key);
      compressedBytes += data.lengthInBytes;
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect(
        frame.image.width,
        lessThanOrEqualTo(entry.value),
        reason: entry.key,
      );
      expect(
        frame.image.height,
        lessThanOrEqualTo(entry.value),
        reason: entry.key,
      );
      frame.image.dispose();
      codec.dispose();
    }

    expect(compressedBytes, lessThan(2 * 1024 * 1024));
  });
}
