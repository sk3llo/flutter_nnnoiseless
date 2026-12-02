import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_nnnoiseless/flutter_nnnoiseless.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Runs inside the built app, so it loads the Rust library exactly the way a
/// real app does (from the app bundle, not from rust/target). Catches a
/// library that was built but not bundled, or bundled under the wrong name.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loads the native library and denoises a session', (_) async {
    final session = await NoiselessSession.create(sampleRate: 16000);
    final samples = Int16List(16000);
    for (var i = 0; i < samples.length; i++) {
      samples[i] = (10000 *
              (0.8 * math.sin(2 * math.pi * 440 * i / 16000) +
                  0.2 * ((i * 2654435761) % 1000 / 500 - 1)))
          .round()
          .clamp(-32768, 32767);
    }

    final result = await session.process(samples.buffer.asUint8List());
    final tail = await session.flush();
    session.dispose();

    // One second at 16 kHz in; nearly all of it back out (the resampler
    // holds a little latency), and one VAD value per 10 ms frame.
    expect(result.audio.length + tail.length,
        greaterThan(samples.lengthInBytes * 0.85));
    expect(result.voiceProbabilities.length, greaterThan(90));
  });
}
