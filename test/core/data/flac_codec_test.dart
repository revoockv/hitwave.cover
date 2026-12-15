import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitwave.cover/core/data/data_sources/flac_decoder.dart';
import 'package:hitwave.cover/core/data/data_sources/flac_encoder.dart';
import 'package:hitwave.cover/core/data/data_sources/take_audio_codec.dart';
import 'package:hitwave.cover/core/data/models/pcm_samples_model.dart';

/// A voice-like signal: two tones and some noise, at [level] of the full scale of [bits] bits.
Int32List voice(int length, int bits, {double level = 0.8, int seed = 1, int zeroBits = 0}) {
  final Random random = Random(seed);
  final double full = (1 << (bits - 1)) - 1;
  return Int32List.fromList(<int>[
    for (int i = 0; i < length; i++)
      (((0.6 * sin(i / 9) + 0.3 * sin(i / 3.1 + 1) + 0.1 * (random.nextDouble() * 2 - 1)) * level * full).round() >>
              zeroBits) <<
          zeroBits,
  ]);
}

PcmSamplesModel pcm(int bits, List<Int32List> channels, {int rate = 48000}) =>
    PcmSamplesModel(sampleRate: rate, bitsPerSample: bits, channels: channels);

/// Encodes [samples], checks that they come back exactly and returns the FLAC file.
Uint8List roundTrip(PcmSamplesModel samples) {
  final Uint8List flac = FlacEncoder.encode(samples);
  expect(FlacDecoder.isFlac(flac), isTrue);
  final PcmSamplesModel back = FlacDecoder.decode(flac);
  expect(back.sampleRate, samples.sampleRate);
  expect(back.bitsPerSample, samples.bitsPerSample);
  expect(back.sameAs(samples), isTrue);
  return flac;
}

void main() {
  test('16-bit mono and stereo come back sample by sample, at about half the size', () {
    roundTrip(pcm(16, <Int32List>[voice(48000, 16)]));
    // A real sung take: the sample of the enhancement settings.
    final Uint8List wav = File('assets/audio/enhance_sample.wav').readAsBytesSync();
    expect(roundTrip(PcmSamplesModel.fromWav(wav)).length, lessThan(wav.length * 0.55));
    roundTrip(pcm(16, <Int32List>[voice(30000, 16), voice(30000, 16, seed: 2, level: 0.4)], rate: 44100));
  });

  test('24-bit stereo comes back, also at full scale and with the side channel at its widest', () {
    roundTrip(pcm(24, <Int32List>[voice(20000, 24, level: 1), voice(20000, 24, level: -1)]));
    final Int32List high = Int32List.fromList(<int>[for (int i = 0; i < 5000; i++) i.isEven ? 8388607 : -8388608]);
    final Int32List low = Int32List.fromList(<int>[for (int i = 0; i < 5000; i++) i.isEven ? -8388608 : 8388607]);
    roundTrip(pcm(24, <Int32List>[high, low]));
  });

  test('silence, a 16-bit take kept in 24 bits, odd and tiny lengths come back', () {
    final Uint8List silence = roundTrip(pcm(16, <Int32List>[Int32List(100000), Int32List(100000)]));
    expect(silence.length, lessThan(1000));
    final PcmSamplesModel padded = pcm(24, <Int32List>[voice(9000, 24, zeroBits: 8)]);
    expect(roundTrip(padded).length, lessThan(FlacEncoder.encode(pcm(16, <Int32List>[voice(9000, 16)])).length * 1.1));
    roundTrip(pcm(16, <Int32List>[voice(4097, 16, level: 0.01)], rate: 22050));
    roundTrip(
      pcm(16, <Int32List>[
        Int32List.fromList(<int>[5, -3, 7]),
      ]),
    );
    roundTrip(pcm(16, <Int32List>[Int32List(0)]));
  });

  test('FLAC files of the reference encoder are read exactly', () {
    final PcmSamplesModel mono = FlacDecoder.decode(File('test/fixtures/flac/voice_16bit_mono.flac').readAsBytesSync());
    final PcmSamplesModel sample = PcmSamplesModel.fromWav(File('assets/audio/enhance_sample.wav').readAsBytesSync());
    expect(mono.length, 48000);
    expect(mono.channels.single, Int32List.sublistView(sample.channels.single, 0, 48000));

    final PcmSamplesModel stereo = FlacDecoder.decode(
      File('test/fixtures/flac/voice_24bit_stereo.flac').readAsBytesSync(),
    );
    expect(stereo.bitsPerSample, 24);
    expect(stereo.length, 24000);
    final ByteData interleaved = ByteData(stereo.length * 8);
    for (int i = 0; i < stereo.length; i++) {
      interleaved
        ..setInt32(i * 8, stereo.channels[0][i], Endian.little)
        ..setInt32(i * 8 + 4, stereo.channels[1][i], Endian.little);
    }
    expect(getCrc32(interleaved.buffer.asUint8List()), 1473673840);
  });

  test('a damaged FLAC file is refused', () {
    final Uint8List flac = FlacEncoder.encode(pcm(16, <Int32List>[voice(10000, 16)]));
    final Uint8List damaged = Uint8List.fromList(flac)..[flac.length ~/ 2] ^= 0x10;
    expect(() => FlacDecoder.decode(damaged), throwsFormatException);
    expect(() => FlacDecoder.decode(Uint8List.sublistView(flac, 0, flac.length - 7)), throwsFormatException);
  });

  test('a WAV take becomes FLAC and back to the same WAV; a float WAV is refused', () {
    final Uint8List wav = pcm(24, <Int32List>[voice(7000, 24), voice(7000, 24, seed: 3)]).toWav();
    final Uint8List flac = TakeAudioCodec.flacOf(wav);
    expect(TakeAudioCodec.isFlac(flac), isTrue);
    expect(TakeAudioCodec.flacOf(flac), same(flac));
    expect(TakeAudioCodec.wavOf(flac), wav);
    expect(TakeAudioCodec.wavOf(wav), same(wav));

    final Uint8List float = Uint8List.fromList(wav)..[20] = 3;
    expect(() => TakeAudioCodec.flacOf(float), throwsFormatException);
  });

  test('the format of a take is told by its extension', () {
    expect(TakeAudioCodec.withoutExtension('/a.b/take_raw.wav'), '/a.b/take_raw');
    expect(TakeAudioCodec.withoutExtension('/a.b/take'), '/a.b/take');
    expect(TakeAudioCodec.isFlacPath('X_RAW.FLAC'), isTrue);
  });
}
