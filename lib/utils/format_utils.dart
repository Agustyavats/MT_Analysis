/// Utility functions for formatting data in the FraudGuard app
class FormatUtils {
  /// Format amount in Indian Rupees with Indian number system
  /// Examples: 1500000 → ₹15,00,000, 25000000 → ₹2,50,00,000
  static String formatINR(num amount) {
    if (amount == 0) return '₹0';

    // Convert to integer for whole rupees
    int rupees = amount.toInt();

    // Handle negative values
    bool isNegative = rupees < 0;
    rupees = rupees.abs();

    String result = _formatIndianNumber(rupees);

    return '${isNegative ? '-' : ''}₹$result';
  }

  /// Format number using Indian numbering system
  static String _formatIndianNumber(int number) {
    String numStr = number.toString();

    if (numStr.length <= 3) {
      return _addCommas(numStr);
    }

    // Indian system: groups of 2 after first 3 digits
    List<String> parts = [];

    // Last 3 digits
    String lastThree = numStr.substring(numStr.length - 3);
    parts.add(lastThree);

    // Remaining digits in groups of 2 from right
    String remaining = numStr.substring(0, numStr.length - 3);
    while (remaining.isNotEmpty) {
      if (remaining.length <= 2) {
        parts.add(remaining);
        break;
      } else {
        String group = remaining.substring(remaining.length - 2);
        parts.add(group);
        remaining = remaining.substring(0, remaining.length - 2);
      }
    }

    // Reverse and join with commas
    return parts.reversed.join(',');
  }

  /// Add commas to a number string (for small numbers)
  static String _addCommas(String numStr) {
    if (numStr.length <= 3) return numStr;

    List<String> parts = [];
    String reversed = numStr.split('').reversed.join('');

    for (int i = 0; i < reversed.length; i += 3) {
      int end = i + 3;
      if (end > reversed.length) end = reversed.length;
      parts.add(reversed.substring(i, end).split('').reversed.join(''));
    }

    return parts.reversed.join(',');
  }
}