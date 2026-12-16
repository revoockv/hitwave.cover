import 'dart:typed_data';

/// What one QR code of a transfer carries: a part of the data, or a mix of parts, with what is needed to put the whole
/// together from any codes in any order.
final class CodeFrameModel {
  /// Bytes of the data in one code; a multiple of four, so the parts can be mixed word by word. With the header it
  /// fills a QR code of version 15, which a phone reads from the screen of another one.
  static const int partSize = 500;

  /// The most parts one transfer may have (2 MB compressed): more would take too long to show.
  static const int maxParts = 4000;

  static const List<int> _marker = <int>[0x48, 0x57, 0x43, 0x31];
  static const int _idOffset = 4;
  static const int _numberOffset = 8;
  static const int _lengthOffset = 12;
  static const int _headerSize = 16;

  /// Checksum of the whole data; tells one transfer from another.
  final int transferId;

  /// Number of the code: below [partCount] it carries that part, above it a mix of parts.
  final int number;

  /// Bytes of the whole data.
  final int length;

  /// The part or the mix, [partSize] bytes.
  final Uint8List part;

  /// Creates a [CodeFrameModel].
  const CodeFrameModel({required this.transferId, required this.number, required this.length, required this.part});

  /// Reads the content of a QR code; `null` when it is not a code of a transfer.
  static CodeFrameModel? decode(Uint8List bytes) {
    if (bytes.length != _headerSize + partSize) return null;
    for (int i = 0; i < _marker.length; i++) {
      if (bytes[i] != _marker[i]) return null;
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int length = data.getUint32(_lengthOffset);
    if (length == 0 || partCountOf(length) > maxParts) return null;
    return CodeFrameModel(
      transferId: data.getUint32(_idOffset),
      number: data.getUint32(_numberOffset),
      length: length,
      part: Uint8List.fromList(Uint8List.sublistView(bytes, _headerSize)),
    );
  }

  /// How many parts data of [length] bytes has.
  static int partCountOf(int length) => (length + partSize - 1) ~/ partSize;

  /// How many parts the whole data has.
  int get partCount => partCountOf(length);

  /// The content of the QR code.
  Uint8List encode() {
    final Uint8List bytes = Uint8List(_headerSize + partSize)
      ..setAll(0, _marker)
      ..setAll(_headerSize, part);
    ByteData.sublistView(bytes)
      ..setUint32(_idOffset, transferId)
      ..setUint32(_numberOffset, number)
      ..setUint32(_lengthOffset, length);
    return bytes;
  }
}
