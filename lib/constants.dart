import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF4A90E2);
const Color secondaryColor = Color(0xFF8E9AAF);
const Color favoriteColor = Color(0xFFEC4899);

Color getPrimaryColor(bool isDarkMode) {
  return isDarkMode ? Color(0xFF8E9AAF) : Color(0xFF4A90E2);
}

final Map<int, String> reverseRoundMapping = {
  1: '2011년 10월',
  2: '2011년 7월',
  3: '2011년 4월',
  4: '2011년 2월',
  5: '2010년 10월',
  6: '2010년 7월',
  7: '2010년 3월',
  8: '2010년 1월',
  9: '2009년 9월',
  10: '2009년 7월',
  11: '2009년 3월',
  12: '2009년 1월',
};


String examSessionToRoundName(dynamic examVal) {
  int? intVal = (examVal is int) ? examVal : int.tryParse(examVal.toString());
  return reverseRoundMapping[intVal] ?? '기타';
}


final List<String> categories = [
  '피부미용학',
  ' 피부학 및 해부생리학',
  '화장품학',
  '피부미용기기학',
  '공중위생학'
];