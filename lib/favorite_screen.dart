import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'house_details_page.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  /// ✅ Load saved houses
  Future<void> _loadFavorites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('favorite_houses');

    if (data != null) {
      List decoded = json.decode(data);
      setState(() {
        favorites = decoded.cast<Map<String, dynamic>>();
      });
    }
  }

  /// ❌ Remove from saved
  Future<void> _removeFromFavorites(String title) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      favorites.removeWhere((house) => house["Title"] == title);
    });

    await prefs.setString('favorite_houses', json.encode(favorites));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Colors.black,
        title: const Text(
          "SAVED PROPERTIES",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.black,

      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: favorites.isEmpty
            ? const Center(
                child: Text(
                  "No saved properties yet",
                  style: TextStyle(fontSize: 18),
                ),
              )
            : ListView.builder(
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  var house = favorites[index];

                  String title = house["Title"] ?? "Unknown";
                  String location = house["Location"] ?? "";
                  String rent = house["Rent"] ?? "N/A";
                  String imageUrl =
                      house["Image_Path"] ?? "https://via.placeholder.com/100";
                  bool isVerified = house["Verified"] == true;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),

                      /// 🖼 Image
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          width: 80,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.home, size: 50),
                        ),
                      ),

                      /// 🏠 Title + Verified
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (isVerified)
                            const Icon(Icons.verified,
                                color: Colors.green, size: 18),
                        ],
                      ),

                      /// 📍 Location + 💰 Rent
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(location,
                              style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(
                            "₹$rent / month",
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      /// ❌ Remove button
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeFromFavorites(title),
                      ),

                      /// 👉 Open details
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HouseDetailPage(house: house),
                          ),
                        ).then((_) => _loadFavorites()); // refresh after back
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}