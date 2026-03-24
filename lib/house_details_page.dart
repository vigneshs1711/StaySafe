import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'smart_price_analyzer_page.dart';

class HouseDetailPage extends StatefulWidget {
  final Map<String, dynamic> house;

  const HouseDetailPage({super.key, required this.house});

  @override
  State<HouseDetailPage> createState() => _HouseDetailPageState();
}

class _HouseDetailPageState extends State<HouseDetailPage> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('favorite_houses');

    if (data != null) {
      List decoded = json.decode(data);
      List<Map<String, dynamic>> favorites =
          List<Map<String, dynamic>>.from(decoded);

      setState(() {
        isFavorite = favorites.any(
          (h) => h["Title"] == widget.house["Title"],
        );
      });
    }
  }

  Future<void> _toggleFavorite() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('favorite_houses');

    List<Map<String, dynamic>> favorites = [];

    if (data != null) {
      List decoded = json.decode(data);
      favorites = List<Map<String, dynamic>>.from(decoded);
    }

    setState(() {
      if (isFavorite) {
        favorites.removeWhere(
          (h) => h["Title"] == widget.house["Title"],
        );
        isFavorite = false;
      } else {
        favorites.add(widget.house);
        isFavorite = true;
      }
    });

    await prefs.setString('favorite_houses', json.encode(favorites));
  }

  Future<void> _openMap() async {
    final double? lat =
        double.tryParse(widget.house["Latitude"]?.toString() ?? "");
    final double? lng =
        double.tryParse(widget.house["Longitude"]?.toString() ?? "");
    final String location = widget.house["Location"]?.toString() ?? "";

    Uri primaryUrl;
    Uri fallbackUrl;

    if (lat != null && lng != null) {
      if (Platform.isAndroid) {
        primaryUrl = Uri.parse("geo:$lat,$lng?q=$lat,$lng");
      } else {
        primaryUrl = Uri.parse(
          "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
        );
      }

      fallbackUrl = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
      );
    } else {
      final encodedLocation = Uri.encodeComponent(location);

      if (Platform.isAndroid) {
        primaryUrl = Uri.parse("geo:0,0?q=$encodedLocation");
      } else {
        primaryUrl = Uri.parse(
          "https://www.google.com/maps/search/?api=1&query=$encodedLocation",
        );
      }

      fallbackUrl = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=$encodedLocation",
      );
    }

    try {
      bool launched = await launchUrl(
        primaryUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        launched = await launchUrl(
          fallbackUrl,
          mode: LaunchMode.externalApplication,
        );
      }

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open map")),
        );
      }
    } catch (_) {
      try {
        final launched = await launchUrl(
          fallbackUrl,
          mode: LaunchMode.externalApplication,
        );

        if (!launched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not open map")),
          );
        }
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Map opening failed")),
        );
      }
    }
  }

  Future<void> _callOwner() async {
    final String phone = widget.house["PhoneNumber"]?.toString() ?? "";

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone number not available")),
      );
      return;
    }

    final Uri callUri = Uri.parse("tel:$phone");

    try {
      final launched = await launchUrl(callUri);

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open dialer")),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Call failed")),
      );
    }
  }

  Future<void> _sendSMS() async {
    final String phone = widget.house["PhoneNumber"]?.toString() ?? "";
    final String owner = widget.house["Owner"]?.toString() ?? "Owner";
    final String title = widget.house["Title"]?.toString() ?? "Property";
    final String location = widget.house["Location"]?.toString() ?? "";

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone number not available")),
      );
      return;
    }

    final String message = Uri.encodeComponent(
      "Hi $owner, I am interested in your property '$title' at $location. I would like to visit. Please confirm.",
    );

    final Uri smsUri = Uri.parse("sms:$phone?body=$message");

    try {
      final launched = await launchUrl(smsUri);

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open SMS app")),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("SMS failed")),
      );
    }
  }

  Widget _buildImage() {
    String? path = widget.house["Image_Path"];

    if (path == null || path.isEmpty) {
      return Image.asset(
        "assets/Final_Logo.png",
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.home, size: 60, color: Colors.black54),
          ),
        ),
      );
    }

    if (path.startsWith("http")) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          "assets/Final_Logo.png",
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            child: const Center(
              child: Icon(Icons.home, size: 60, color: Colors.black54),
            ),
          ),
        ),
      );
    } else {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          "assets/Final_Logo.png",
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            child: const Center(
              child: Icon(Icons.home, size: 60, color: Colors.black54),
            ),
          ),
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "booked":
        return Colors.red;
      case "available":
        return Colors.green;
      case "pending":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.house["Title"]?.toString() ?? "Unknown";
    final String location = widget.house["Location"]?.toString() ?? "";
    final String rent = widget.house["Rent"]?.toString() ?? "N/A";
    final String owner = widget.house["Owner"]?.toString() ?? "Not Available";
    final String phoneNumber =
        widget.house["PhoneNumber"]?.toString() ?? "Not Available";
    final String status = widget.house["Status"]?.toString() ?? "Available";
    final String rating = widget.house["Rating"]?.toString() ?? "N/A";
    final bool verified = widget.house["Verified"] == true;
    final String type = widget.house["Type"]?.toString() ?? "";
    final String furnishing = widget.house["Furnishing"]?.toString() ?? "";

    final bool isBooked = status.toLowerCase() == "booked";

    final double ratingVal = double.tryParse(rating) ?? 0;
    final double trustScore = ratingVal + (verified ? 1 : 0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 220,
                width: double.infinity,
                child: _buildImage(),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _openMap,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.blue,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              style: const TextStyle(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "₹$rent / month",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          verified ? Icons.verified : Icons.warning,
                          color: verified ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            verified ? "Verified Property" : "Not Verified",
                            style: TextStyle(
                              color: verified ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getStatusColor(status)),
                      ),
                      child: Text(
                        "Status: $status",
                        style: TextStyle(
                          color: _getStatusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text("⭐ Rating: $rating"),
                    Text("🔒 Trust Score: ${trustScore.toStringAsFixed(1)} / 10"),
                    const SizedBox(height: 20),
                    const Text(
                      "Property Details",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow("Owner", owner),
                    _buildDetailRow("Phone", phoneNumber),
                    _buildDetailRow("Type", type),
                    _buildDetailRow("Furnishing", furnishing),
                    _buildDetailRow("Status", status),
                    const SizedBox(height: 24),

                    const Text(
                      "Smart Price Analyzer",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SmartPriceAnalyzerPage(house: widget.house),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.psychology,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Analyze House Price",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Check if this property is worth the price",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: phoneNumber == "Not Available"
                            ? null
                            : _callOwner,
                        icon: const Icon(Icons.call),
                        label: const Text("Call Owner"),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isBooked ? Colors.grey : Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: isBooked
                            ? null
                            : () async {
                                await _sendSMS();

                                if (!mounted) return;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "SMS opened. Send request to owner!",
                                    ),
                                  ),
                                );
                              },
                        child: Text(
                          isBooked ? "Already Booked" : "Request Visit",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}