import 'package:flutter/material.dart';

// urls and const strings
// const url = "http://localhost:8000/api";
const url = "https://api.maxximaa.com/api";
const imageUrl = "https://api.maxximaa.com/storage/backgrounds";

int totalPolling =7;
int messagePolling =5;
// numbers
double mLradius = 15;
double mMradius = 12;
double mSradius = 8;

double mXLpadding = 18;
double mLpadding = 12;
double mMpadding = 8;
double mSpadding = 4;
//Colors
Color upgrade = Colors.purpleAccent.withAlpha(40);






// اینستنس‌های آماده

// لیست رنگ‌های لیبل - بر اساس سیستم آتلاسیان
List<Color> labelColor = [
  Color(0xFFF87168), // قرمز - --ds-background-accent-red-subtle
  Color(0xFFFCA700), // نارنجی - --ds-background-accent-orange-subtle
  Color(0xFFEED12B), // زرد - --ds-background-accent-yellow-subtle
  Color(0xFF4BCE97), // سبز - --ds-background-accent-green-subtle
  Color(0xFF669DF1), // آبی - --ds-background-accent-blue-subtle
  Color(0xFFC97CF4), // بنفش - --ds-background-accent-purple-subtle
  Color(0xFFE774BB), // صورتی - --ds-background-accent-magenta-subtle
  Color(0xFF8C8F97), // خاکستری - --ds-background-accent-gray-subtle
  Color(0xFF6A9A23), // لیمویی - --ds-background-accent-lime-bolder
];

// گرادینت‌های بر اساس سیستم آتلاسیان
class TrelloGradients {
  // آبی
  static final Gradient blue = LinearGradient(
    colors: [
      Color(0xFF1868DB),
      Color(0xFF357DE8),
    ], // --ds-background-accent-blue
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // سبز
  static final Gradient green = LinearGradient(
    colors: [
      Color(0xFF216E4E),
      Color(0xFF22A06B),
    ], // --ds-background-accent-green
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // قرمز
  static final Gradient red = LinearGradient(
    colors: [
      Color(0xFFAE2E24),
      Color(0xFFF87168),
    ], // --ds-background-accent-red
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // نارنجی
  static final Gradient orange = LinearGradient(
    colors: [
      Color(0xFF9E4C00),
      Color(0xFFFCA700),
    ], // --ds-background-accent-orange
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // زرد
  static final Gradient yellow = LinearGradient(
    colors: [
      Color(0xFF7F5F01),
      Color(0xFFEED12B),
    ], // --ds-background-accent-yellow
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // بنفش
  static final Gradient purple = LinearGradient(
    colors: [
      Color(0xFF803FA5),
      Color(0xFFC97CF4),
    ], // --ds-background-accent-purple
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // صورتی
  static final Gradient pink = LinearGradient(
    colors: [
      Color(0xFF943D73),
      Color(0xFFE774BB),
    ], // --ds-background-accent-magenta
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // لیمویی
  static final Gradient lime = LinearGradient(
    colors: [
      Color(0xFF4C6B1F),
      Color(0xFF94C748),
    ], // --ds-background-accent-lime
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // فیروزه‌ای
  static final Gradient teal = LinearGradient(
    colors: [
      Color(0xFF206A83),
      Color(0xFF6CC3E0),
    ], // --ds-background-accent-teal
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // خاکستری
  static final Gradient gray = LinearGradient(
    colors: [
      Color(0xFF505258),
      Color(0xFF8C8F97),
    ], // --ds-background-accent-gray
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// کلاس کمکی برای مدیریت گرادینت‌ها
class GradientHelper {
  static List<Gradient> get allGradients => [
    TrelloGradients.blue,
    TrelloGradients.green,
    TrelloGradients.red,
    TrelloGradients.orange,
    TrelloGradients.yellow,
    TrelloGradients.purple,
    TrelloGradients.pink,
    TrelloGradients.lime,
    TrelloGradients.teal,
    TrelloGradients.gray,
  ];

  static Gradient getByIndex(int index) {
    return allGradients[index % allGradients.length];
  }
}

List finalBgBoard = [
  TrelloGradients.blue,
  TrelloGradients.green,
  TrelloGradients.red,
  TrelloGradients.orange,
  TrelloGradients.yellow,
  TrelloGradients.purple,
  TrelloGradients.pink,
  TrelloGradients.lime,
  TrelloGradients.teal,
  TrelloGradients.gray,
  Color(0xFFFF5C5C),
  Color(0xFFFFAF3F),
  Color(0xFFF2D600),
  Color(0xFF61BD4F),
  Color(0xFF0079BF),
  Color(0xFFC377E0),
  Color(0xFFFF78CB),
  Color(0xFFFF5C5C),
  Color(0xFF344563),
];
List images = [
  "images/backgroundphotos/1.jpg",
  "images/backgroundphotos/2.jpg",
  "images/backgroundphotos/3.jpg",
  "images/solo.jpg",
];
