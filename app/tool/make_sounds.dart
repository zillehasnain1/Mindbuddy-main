// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Makes the four Calm Corner loops in `assets/audio/` (spec §7.7).
///
/// Run from `app/`:  dart run tool/make_sounds.dart
///
/// Everything is computed from random noise and sine waves with a fixed seed,
/// so the files are this project's own work and can be made again exactly.
const int rate = 22050;
const int seconds = 24;
const int length = rate * seconds;

/// Extra samples, faded into the start so that the loop has no seam.
const int overlap = rate * 2;

void main() {
  write('brown', loop(brown(Random(1))), 0.32);
  write('rain', rain(), 0.42);
  write('waves', waves(), 0.55);
  write('night', night(), 0.40);
}

Float64List white(Random random, [int count = length + overlap]) =>
    Float64List.fromList(
      List.generate(count, (_) => random.nextDouble() * 2 - 1),
    );

/// White noise through a leaky integrator.
Float64List brown(Random random) {
  final noise = white(random);
  var last = 0.0;
  for (var i = 0; i < noise.length; i++) {
    last = (last + 0.02 * noise[i]) / 1.02;
    noise[i] = last;
  }
  return normalise(noise);
}

Float64List lowPass(Float64List input, double hertz) {
  final a = 1 - exp(-2 * pi * hertz / rate);
  final out = Float64List(input.length);
  var last = 0.0;
  for (var i = 0; i < input.length; i++) {
    last += a * (input[i] - last);
    out[i] = last;
  }
  return out;
}

Float64List highPass(Float64List input, double hertz) {
  final low = lowPass(input, hertz);
  return Float64List.fromList([
    for (var i = 0; i < input.length; i++) input[i] - low[i],
  ]);
}

Float64List normalise(Float64List input) {
  final peak = input.fold(1e-9, (double m, v) => max(m, v.abs()));
  return Float64List.fromList([for (final v in input) v / peak]);
}

/// Equal-power crossfade of the tail into the head.
Float64List loop(Float64List input) {
  final out = Float64List(length);
  for (var i = 0; i < length; i++) {
    if (i < overlap) {
      final t = i / overlap * pi / 2;
      out[i] = input[i] * sin(t) + input[length + i] * cos(t);
    } else {
      out[i] = input[i];
    }
  }
  return out;
}

Float64List rain() {
  final random = Random(2);
  final bed = normalise(lowPass(highPass(white(random), 500), 5200));
  final low = normalise(lowPass(white(random), 260));
  final out = loop(
    Float64List.fromList([
      for (var i = 0; i < bed.length; i++) bed[i] * 0.5 + low[i] * 0.22,
    ]),
  );
  // Single drops, wrapped round the end so that none is cut off.
  for (var drop = 0; drop < seconds * 26; drop++) {
    final at = random.nextInt(length);
    final pitch = 1400 + random.nextDouble() * 3200;
    final loud = 0.05 + random.nextDouble() * 0.16;
    for (var i = 0; i < rate ~/ 40; i++) {
      final t = i / rate;
      out[(at + i) % length] += loud * exp(-t * 240) * sin(2 * pi * pitch * t);
    }
  }
  return out;
}

Float64List waves() {
  final random = Random(3);
  final deep = loop(brown(random));
  final hiss = loop(normalise(lowPass(highPass(white(random), 700), 4200)));
  final out = Float64List(length);
  for (var i = 0; i < length; i++) {
    // Three waves of eight seconds, so the loop ends where it starts. Each one
    // comes in faster than it goes out.
    final p = (i / rate / 8) % 1;
    final swell = p < 0.38
        ? pow(sin(p / 0.38 * pi / 2), 2).toDouble()
        : pow(cos((p - 0.38) / 0.62 * pi / 2), 2).toDouble();
    out[i] = deep[i] * (0.35 + 0.65 * swell) + hiss[i] * 0.55 * swell * swell;
  }
  return out;
}

Float64List night() {
  final random = Random(4);
  final air = loop(normalise(lowPass(brown(random), 420)));
  final out = Float64List.fromList([for (final v in air) v * 0.42]);

  // Three crickets, each with its own pitch, distance and rhythm. Every period
  // divides the 24 seconds.
  for (final (pitch, period, offset, loud) in [
    (4150.0, 1.5, 0.0, 0.15),
    (4620.0, 2.0, 0.7, 0.09),
    (3780.0, 3.0, 1.9, 0.06),
  ]) {
    for (var start = offset; start < seconds; start += period) {
      for (var pulse = 0; pulse < 4; pulse++) {
        final at = ((start + pulse * 0.055) * rate).round();
        final count = (0.036 * rate).round();
        for (var i = 0; i < count; i++) {
          final shape = pow(sin(pi * i / count), 2);
          out[(at + i) % length] +=
              loud * shape * sin(2 * pi * pitch * i / rate);
        }
      }
    }
  }
  return out;
}

void write(String name, Float64List samples, double loudness) {
  final peak = normalise(samples);
  final bytes = ByteData(44 + length * 2);
  void text(int at, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  bytes.setUint32(4, 36 + length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  bytes
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  bytes.setUint32(40, length * 2, Endian.little);

  var sum = 0.0;
  for (final v in peak) {
    sum += v * v;
  }
  // Match how loud they sound, not how high they peak, without clipping.
  final gain = min(0.92, loudness * 0.4 / sqrt(sum / length));
  for (var i = 0; i < length; i++) {
    bytes.setInt16(44 + i * 2, (peak[i] * gain * 32767).round(), Endian.little);
  }

  final file = File('assets/audio/$name.wav')
    ..writeAsBytesSync(bytes.buffer.asUint8List());
  print('${file.path}  ${file.lengthSync() ~/ 1024} KB  gain $gain');
}
