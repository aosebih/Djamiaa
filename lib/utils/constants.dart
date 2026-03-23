import 'package:flutter/material.dart';

class AppColors {
  static const Color greenPrimary = Color(0xFF43A047); // Brighter Green
  static const Color greenDark = Color(0xFF2E7D32);
  static const Color greenLight = Color(0xFF81C784);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFFF5F5F5);
  static const Color black = Color(0xFF212121);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF43A047);
}

class AppStrings {
  static const String appName = 'جمعية العلماء المسلمين الجزائريين';
  static const String branch = 'شعبة بلعسل';
  
  // Navigation
  static const String home = 'الرئيسية';
  static const String schools = 'المدارس';
  static const String students = 'الطلاب';
  static const String hifd = 'الحفظ';
  
  // Buttons
  static const String add = 'إضافة';
  static const String edit = 'تعديل';
  static const String delete = 'حذف';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String search = 'بحث';
  
  // Messages
  static const String confirmDelete = 'هل أنت متأكد من الحذف؟';
  static const String success = 'تم بنجاح';
  static const String error = 'خطأ';
  
  // Student Fields
  static const String studentName = 'الاسم الكامل';
  static const String studentId = 'رقم التسجيل';
  static const String birthDate = 'تاريخ الميلاد';
  static const String phone = 'رقم الهاتف';
  static const String address = 'العنوان';
  static const String school = 'المدرسة';
  static const String level = 'المستوى';
  static const String juz = 'الجزء';
  static const String hifdStatus = 'حالة الحفظ';
  
  // School Fields
  static const String schoolName = 'اسم المدرسة';
  static const String schoolType = 'النوع';
  static const String boys = 'بنين';
  static const String girls = 'بنات';
  static const String principal = 'المدير';
  static const String addressSchool = 'العنوان';
}
