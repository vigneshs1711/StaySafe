import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HouseDataLoader {
  static Future<List<Map<String, dynamic>>> loadHouseData() async {
    try {
      String jsonString = await rootBundle.loadString('assets/houses.json');
      List<dynamic> jsonList = json.decode(jsonString);

      List<Map<String, dynamic>> assetHouses =
          jsonList.map((house) => Map<String, dynamic>.from(house)).toList();

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userData = prefs.getString("user_added_houses");

      List<Map<String, dynamic>> userHouses = [];
      if (userData != null) {
        List<dynamic> decoded = json.decode(userData);
        userHouses =
            decoded.map((house) => Map<String, dynamic>.from(house)).toList();
      }

      return [...assetHouses, ...userHouses];
    } catch (e) {
      return [];
    }
  }
}