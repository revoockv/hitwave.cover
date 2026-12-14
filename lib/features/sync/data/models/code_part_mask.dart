import 'dart:typed_data';

/// Which parts a code carries, one bit for each. Both devices work it out from the number of the code, so it must give
/// the same bits in a browser and in an app.
abstract final class CodePartMask {
  /// Parts in one word of a mask.
  static const int wordBits = 32;

  static const int _wordMask = 0xFFFFFFFF;
  static const int _halfBits = 16;
  static const int _halfMask = 0xFFFF;
  static const int _step = 0x9E3779B9;
  static const int _factorA = 0x85EBCA6B;
  static const int _factorB = 0xC2B2AE35;
  static const int _shiftA = 13;

  /// The mask of the code [number] of the transfer [transferId] with [partCount] parts: that part alone for the first
  /// [partCount] codes, about half of the parts, at random, for the others.
  static Uint32List of({required int transferId, required int number, required int partCount}) {
    final Uint32List mask = Uint32List((partCount + wordBits - 1) ~/ wordBits);
    if (number < partCount) {
      mask[number ~/ wordBits] = 1 << (number % wordBits);
      return mask;
    }
    final int seed = _scramble(transferId ^ _scramble(number));
    for (int i = 0; i < mask.length; i++) {
      mask[i] = _scramble((seed + _multiply(i + 1, _step)) & _wordMask);
    }
    final int extra = partCount % wordBits;
    if (extra != 0) mask[mask.length - 1] &= (1 << extra) - 1;
    return mask;
  }

  /// Whether [mask] has the part [index].
  static bool has(Uint32List mask, int index) => mask[index ~/ wordBits] & (1 << (index % wordBits)) != 0;

  /// Mixes [other] into [target].
  static void mix(Uint32List target, Uint32List other) {
    for (int i = 0; i < target.length; i++) {
      target[i] ^= other[i];
    }
  }

  /// Spreads every bit of [value] over the whole word (the finalizer of MurmurHash3). It multiplies on purpose: with
  /// shifts and XOR alone the masks of different codes would depend on each other and the gaps would never fill.
  static int _scramble(int value) {
    int word = value;
    word = _multiply(word ^ (word >>> _halfBits), _factorA);
    word = _multiply(word ^ (word >>> _shiftA), _factorB);
    return word ^ (word >>> _halfBits);
  }

  /// The low 32 bits of [a] × [b], in halves: the numbers of JavaScript are exact only up to 53 bits.
  static int _multiply(int a, int b) {
    final int high = ((a >>> _halfBits) * b) & _halfMask;
    return ((a & _halfMask) * b + (high << _halfBits)) & _wordMask;
  }
}
