import 'package:flutter/material.dart';
import 'smart_price_analyzer.dart';

class SmartPriceAnalyzerPage extends StatelessWidget {
  final Map<String, dynamic> house;

  const SmartPriceAnalyzerPage({
    super.key,
    required this.house,
  });

  Color _getAnalyzerColor(String verdict) {
    switch (verdict) {
      case "Worth It":
        return Colors.green;
      case "Reasonable":
        return Colors.orange;
      case "Not Worth It":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getAnalyzerIcon(String verdict) {
    switch (verdict) {
      case "Worth It":
        return Icons.thumb_up_alt;
      case "Reasonable":
        return Icons.balance;
      case "Not Worth It":
        return Icons.warning_amber_rounded;
      default:
        return Icons.analytics;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title = house["Title"]?.toString() ?? "Unknown";
    final String location = house["Location"]?.toString() ?? "";
    final String rent = house["Rent"]?.toString() ?? "N/A";
    final String type = house["Type"]?.toString() ?? "";
    final String furnishing = house["Furnishing"]?.toString() ?? "";
    final String rating = house["Rating"]?.toString() ?? "N/A";
    final bool verified = house["Verified"] == true;

    final Map<String, dynamic> analysis = SmartPriceAnalyzer.analyze(house);
    final String verdict = analysis["verdict"]?.toString() ?? "";
    final String label = analysis["label"]?.toString() ?? "";
    final String reason = analysis["reason"]?.toString() ?? "";
    final int expectedMin = analysis["expectedMin"] ?? 0;
    final int expectedMax = analysis["expectedMax"] ?? 0;

    final Color analyzerColor = _getAnalyzerColor(verdict);
    final IconData analyzerIcon = _getAnalyzerIcon(verdict);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Smart Price Analyzer",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.black,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: analyzerColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: analyzerColor, width: 1.3),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: analyzerColor.withOpacity(0.15),
                      child: Icon(
                        analyzerIcon,
                        color: analyzerColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      style: TextStyle(
                        color: analyzerColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      verdict,
                      style: TextStyle(
                        color: analyzerColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Property Overview",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                children: [
                  _buildRow("Title", title),
                  _buildRow("Location", location),
                  _buildRow("Rent", "₹$rent / month"),
                  _buildRow("Type", type),
                  _buildRow("Furnishing", furnishing),
                  _buildRow("Rating", rating),
                  _buildRow("Verified", verified ? "Yes" : "No"),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "AI Analysis",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                children: [
                  Text(
                    reason,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildRow(
                          "Expected Range",
                          "₹$expectedMin - ₹$expectedMax",
                        ),
                        _buildRow("Actual Rent", "₹$rent"),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Recommendation",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                children: [
                  Text(
                    verdict == "Worth It"
                        ? "This property looks like a strong option for the given price and area."
                        : verdict == "Reasonable"
                            ? "This property is fairly priced. You can consider it if the features match your needs."
                            : "This property appears expensive for its area and features. Compare it with similar listings before deciding.",
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Color(0x11000000),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}