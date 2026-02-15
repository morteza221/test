import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/model/user.dart';
import 'package:flow/screen/auth/code.dart';
import 'package:flow/screen/auth/login.dart';
import 'package:flow/screen/auth/signup.dart';
import 'package:flow/screen/mobile/home.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/hive_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/common/alert.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;


class Auth {
  static Future<void> sendCode(email, context) async {
    try {
      final response = await http
          .post(Uri.parse("$url/users/send-code"), body: {'email': email})
          .timeout(Duration(seconds: 5));
      if (response.statusCode == 401) {
        MAlert.show(
          context: context,
          message: "یک کاربر با ایمیل مورد نظر از قبل وجود دارد.",
        );
      } else if (response.statusCode == 200) {
        Get.to(() => CodePage(email: email, isResetPassword: false));
      }
    } catch (e) {
      MAlert.show(
        context: context,
        message: "ارسال کد ناموفق بود. لطفا دوباره امتحان کنید.",
      );
    }
  }

  static Future<void> register(code, email, context) async {
    try {
      final response = await http.post(
        Uri.parse("$url/users/register"),
        body: {'code': code, "email": email},
      );
      if (response.statusCode == 200) {
        Get.to(() => SignupPage(email: email));
      } else if (response.statusCode == 401) {
        MAlert.show(
          context: context,
          message: "کد وارد شده اشتباه است. لطفا دوباره امتحان کنید.",
        );
      }
    } catch (e) {
      MAlert.show(
        context: context,
        message: "احراز هویت ناموفق بود. لطفا دوباره امتحان کنید.",
      );
    }
  }

  static Future<void> signup(
    email,
    name,
    username,
    password,
    passwordC,
    context,
  ) async {
    try {
      final r = await http.post(
        Uri.parse("$url/users/signup"),
        body: {
          "email": email,
          "name": name,
          "username": username,
          "password": password,
          "password_confirmation": passwordC,
        },
      );
      if (r.statusCode == 200) {
        saveUser(jsonDecode(r.body));
        Get.offAll(() => HomeScreen());
      }
      if (r.statusCode == 401) {
        MAlert.show(
          context: context,
          message:
              "این نام کاربری از قبل وجود دارد. لطفا یک نام کاربری دیگری انتخاب کنید.",
        );
      }
    } catch (e) {
      MAlert.show(
        context: context,
        message: "ثبت نام ناموفق بود. لطفا دوباره امتحان کنید.",
      );
    }
  }

  static Future<void> login(username, password, context) async {
    try {
      final response = await http.post(
        Uri.parse("$url/users/login"),
        body: {"username": username, "password": password},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveUser(data);
        Get.offAll(() => HomeScreen());
      } else if (response.statusCode == 401 || response.statusCode == 422) {
        MAlert.show(
          context: context,
          message:
              "ایمیل یا رمز عبور اشتباه است. لطفاً اطلاعات را بررسی کرده و دوباره تلاش کنید.",
        );
      }
    } catch (e) {
      MAlert.show(context: context, message: "خطا در انجام عملیات");
    }
  }

  static Future<void> logout() async {
   await HiveController().clearAll();
    final r =await http.delete(Uri.parse("$url/users/logout"), headers: Auth.header);
    dd(r.statusCode);
    await UserService().logout();
    Get.offAll(() => LoginPage());
  }

  static Map<String, String> get header {
    final token = UserService().token;
    return {"Authorization": "Bearer $token"};
  }

  static Future<void> saveUser(data) async {
    UserModel user = UserModel.fromJson(data['user']);
    await UserService().login(user);
  }

  static Future<Widget> isLogin() async {
    if (UserService().isLoggedIn) {
      return HomeScreen();
    }
    return LoginPage();
  }
}
