/// GSTIN (GST identification number) format/checksum validation.
///
/// Ported from the reference VB6 module (`checkGSTIN`/`CheckSum`/
/// `GSTINErrorMsg`) used across the rest of the business's tooling, so the
/// same 15-character GSTIN is judged the same way everywhere.
library;

/// Bit flags mirroring the VB6 `GSTINError` enum. Multiple flags can be
/// combined (summed) into a single mask, matching the original's design.
class GstinError {
  static const int noError = 0;
  static const int short15 = 1;
  static const int stateCode = 2;
  static const int char13 = 4;
  static const int char14 = 8;
  static const int pan = 16;
  static const int panStatus = 32;
  static const int checkDigit = 64;
}

const _panStatusLetters = ["A", "B", "C", "F", "G", "H", "J", "L", "P", "T"];
const _panPattern = r"^[A-Z]{5}[0-9]{4}[A-Z]$";
const _symbols = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";

/// Port of the VB6 `CheckSum()` function: recomputes the GSTIN's 15th
/// (check) character from its first 14 characters.
String gstinChecksum(String gstin) {
  final gstin14 = gstin.toUpperCase().substring(0, 14);
  const mode = _symbols.length;

  var factor = 2;
  var sum = 0;

  for (var i = gstin14.length - 1; i >= 0; i--) {
    final codePoint = _symbols.indexOf(gstin14[i]);
    var digit = factor * codePoint;
    factor = factor == 2 ? 1 : 2;
    digit = (digit ~/ mode) + (digit % mode);
    sum += digit;
  }

  final checkCodePoint = (mode - (sum % mode)) % mode;
  return _symbols[checkCodePoint];
}

/// Port of the VB6 `checkGSTIN()` function. Returns a combined [GstinError]
/// bitmask (0 == valid). When [gstStateId] is supplied, the GSTIN's first
/// 2 digits are checked against it (zero-padded to 2 digits), matching the
/// VB6 code's `Format(gststateid, "00")` comparison.
int checkGstin(String gstin, {int? gstStateId}) {
  var result = GstinError.noError;

  final value = gstin.toUpperCase();

  if (value.length != 15) {
    return GstinError.short15;
  }

  if (gstStateId != null && gstStateId != 0) {
    final expectedStateCode = gstStateId.toString().padLeft(2, "0");
    if (value.substring(0, 2) != expectedStateCode) {
      result += GstinError.stateCode;
    }
  }

  final char13 = value[12];
  final isDigit13 = char13.codeUnitAt(0) >= "1".codeUnitAt(0) &&
      char13.codeUnitAt(0) <= "9".codeUnitAt(0);
  final isLetter13 = char13.codeUnitAt(0) >= "A".codeUnitAt(0) &&
      char13.codeUnitAt(0) <= "Z".codeUnitAt(0);
  if (!isDigit13 && !isLetter13) {
    result += GstinError.char13;
  }

  if (value[13] != "Z") {
    result += GstinError.char14;
  }

  if (value[14] != gstinChecksum(value)) {
    result += GstinError.checkDigit;
  }

  if (!RegExp(_panPattern).hasMatch(value.substring(2, 12))) {
    result += GstinError.pan;
  }

  if (!_panStatusLetters.contains(value[5])) {
    result += GstinError.panStatus;
  }

  return result;
}

/// Decomposes an error mask from [checkGstin] into every applicable message.
/// (The VB6 `GSTINErrorMsg` only matched a single exact flag value and fell
/// back to a generic "Wrong GSTIN" for any combination — since the mask can
/// legitimately carry several simultaneous errors, this lists all of them.)
List<String> gstinErrorMessages(int errorMask) {
  if (errorMask == GstinError.noError) return [];

  if (errorMask == GstinError.short15) {
    return ["GSTIN must be 15 characters"];
  }

  final messages = <String>[];

  if (errorMask & GstinError.stateCode != 0) {
    messages.add("Wrong State Code");
  }
  if (errorMask & GstinError.char13 != 0) {
    messages.add("Wrong C13");
  }
  if (errorMask & GstinError.char14 != 0) {
    messages.add("Wrong C14");
  }
  if (errorMask & GstinError.pan != 0) {
    messages.add("Wrong PAN");
  }
  if (errorMask & GstinError.panStatus != 0) {
    messages.add("Wrong C6");
  }
  if (errorMask & GstinError.checkDigit != 0) {
    messages.add("Wrong Check Digit (C15)");
  }

  return messages.isEmpty ? ["Wrong GSTIN"] : messages;
}
