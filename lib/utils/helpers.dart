import 'package:intl/intl.dart';

class Helpers {
  /// 오늘 날짜를 YYYY-MM-DD 형식으로 반환
  static String getTodayString() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// 날짜 문자열이 오늘인지 확인
  static bool isToday(String dateString) {
    return dateString == getTodayString();
  }

  /// 날짜 문자열이 유효한지 확인
  static bool isValidDateString(String dateString) {
    try {
      DateTime.parse(dateString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 텍스트 길이 제한 확인
  static bool isTextLengthValid(String text, int maxLength) {
    return text.length <= maxLength;
  }
}
