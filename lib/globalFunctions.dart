import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class globalFunctions{

  // Dates come from the database as yyyy-MM-dd (or yyyy-MM-dd HH:mm:ss for
  // datetime columns) - these only reformat that string for display, the
  // database/API format is untouched.
  static String formatDisplayDate(dynamic rawDate) {
    final str = rawDate?.toString() ?? "";

    if (str.isEmpty) return "-";

    try {
      return DateFormat("dd-MM-yyyy").format(DateTime.parse(str));
    } catch (_) {
      return str;
    }
  }

  static String formatDisplayDateTime(dynamic rawDate) {
    final str = rawDate?.toString() ?? "";

    if (str.isEmpty) return "-";

    try {
      return DateFormat("dd-MM-yyyy hh:mm a").format(DateTime.parse(str));
    } catch (_) {
      return str;
    }
  }

  static const List<String> _ones = [
    "", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight",
    "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen",
    "Sixteen", "Seventeen", "Eighteen", "Nineteen",
  ];

  static const List<String> _tens = [
    "", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy",
    "Eighty", "Ninety",
  ];

  static String _twoDigitsInWords(int n) {
    if (n < 20) return _ones[n];

    return _tens[n ~/ 10] +
        (n % 10 != 0 ? " ${_ones[n % 10]}" : "");
  }

  static String _threeDigitsInWords(int n) {
    final hundred = n ~/ 100;
    final rest = n % 100;

    String result = "";

    if (hundred > 0) result += "${_ones[hundred]} Hundred";

    if (rest > 0) {
      result += (result.isNotEmpty ? " " : "") + _twoDigitsInWords(rest);
    }

    return result;
  }

  // Indian numbering (crore/lakh/thousand), e.g. 123456 -> "One Lakh
  // Twenty Three Thousand Four Hundred Fifty Six".
  static String _integerToWords(int number) {
    if (number == 0) return "Zero";

    final crore = number ~/ 10000000;
    number %= 10000000;

    final lakh = number ~/ 100000;
    number %= 100000;

    final thousand = number ~/ 1000;
    number %= 1000;

    final hundred = number;

    final parts = <String>[];

    if (crore > 0) parts.add("${_threeDigitsInWords(crore)} Crore");
    if (lakh > 0) parts.add("${_threeDigitsInWords(lakh)} Lakh");
    if (thousand > 0) parts.add("${_threeDigitsInWords(thousand)} Thousand");
    if (hundred > 0) parts.add(_threeDigitsInWords(hundred));

    return parts.join(" ");
  }

  static String amountInWords(double amount) {
    final rupees = amount.floor();
    final paise = ((amount - rupees) * 100).round();

    String result = "${_integerToWords(rupees)} Rupees";

    if (paise > 0) {
      result += " and ${_integerToWords(paise)} Paise";
    }

    return "$result Only";
  }

  static void showAlertDialog(BuildContext context, String title, String content, String btnValue) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Dismiss dialog
              },
              child: Text(btnValue),
            ),
          ],
        );
      },
    );
  }
}