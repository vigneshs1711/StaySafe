class SmartPriceAnalyzer {
  static Map<String, dynamic> analyze(Map<String, dynamic> house) {
    final String location = house["Location"]?.toString() ?? "";
    final String type = house["Type"]?.toString() ?? "";
    final String furnishing = house["Furnishing"]?.toString() ?? "";
    final bool verified = house["Verified"] == true;
    final double rating =
        double.tryParse(house["Rating"]?.toString() ?? "0") ?? 0;
    final double rent =
        double.tryParse(house["Rent"]?.toString() ?? "0") ?? 0;

    double expectedMin = _baseMin(location, type);
    double expectedMax = _baseMax(location, type);

    if (furnishing.toLowerCase() == "fully furnished") {
      expectedMin += 2000;
      expectedMax += 4000;
    } else if (furnishing.toLowerCase() == "semi-furnished") {
      expectedMin += 1000;
      expectedMax += 2000;
    }

    if (verified) {
      expectedMin += 500;
      expectedMax += 1000;
    }

    if (rating >= 4.5) {
      expectedMin += 500;
      expectedMax += 1500;
    }

    String verdict;
    String label;
    String reason;

    if (rent < expectedMin) {
      verdict = "Worth It";
      label = "Good Deal";
      reason =
          "This property is priced below the expected range for its location and features.";
    } else if (rent >= expectedMin && rent <= expectedMax) {
      verdict = "Reasonable";
      label = "Fair Price";
      reason =
          "This property is priced fairly based on location, type, furnishing, verification, and rating.";
    } else {
      verdict = "Not Worth It";
      label = "Overpriced";
      reason =
          "This property looks costly compared to similar homes in this location.";
    }

    return {
      "verdict": verdict,
      "label": label,
      "reason": reason,
      "expectedMin": expectedMin.toInt(),
      "expectedMax": expectedMax.toInt(),
    };
  }

  static double _baseMin(String location, String type) {
    final String loc = location.toLowerCase();
    final String t = type.toLowerCase();

    if (loc == "chennai") {
      if (t == "apartment") return 10000;
      if (t == "studio") return 7000;
      if (t == "villa") return 22000;
      if (t == "flat") return 11000;
      if (t == "pg") return 5000;
      if (t == "room") return 4000;
      if (t == "penthouse") return 35000;
    }

    if (loc == "bangalore") {
      if (t == "apartment") return 14000;
      if (t == "studio") return 9000;
      if (t == "villa") return 25000;
      if (t == "flat") return 15000;
      if (t == "pg") return 6000;
      if (t == "room") return 5000;
      if (t == "penthouse") return 40000;
    }

    if (loc == "mumbai") {
      if (t == "apartment") return 18000;
      if (t == "studio") return 12000;
      if (t == "villa") return 30000;
      if (t == "flat") return 20000;
      if (t == "penthouse") return 50000;
      if (t == "pg") return 8000;
      if (t == "room") return 7000;
    }

    if (loc == "pune") {
      if (t == "apartment") return 11000;
      if (t == "studio") return 8000;
      if (t == "villa") return 20000;
      if (t == "flat") return 12000;
      if (t == "pg") return 5000;
      if (t == "room") return 4000;
      if (t == "penthouse") return 30000;
    }

    if (loc == "coimbatore") {
      if (t == "apartment") return 8000;
      if (t == "studio") return 6000;
      if (t == "villa") return 16000;
      if (t == "flat") return 9000;
      if (t == "pg") return 4000;
      if (t == "room") return 3500;
      if (t == "penthouse") return 22000;
    }

    if (loc == "hyderabad") {
      if (t == "apartment") return 12000;
      if (t == "studio") return 8000;
      if (t == "villa") return 22000;
      if (t == "flat") return 13000;
      if (t == "pg") return 5000;
      if (t == "room") return 4000;
      if (t == "penthouse") return 32000;
    }

    return 8000;
  }

  static double _baseMax(String location, String type) {
    final String loc = location.toLowerCase();
    final String t = type.toLowerCase();

    if (loc == "chennai") {
      if (t == "apartment") return 18000;
      if (t == "studio") return 11000;
      if (t == "villa") return 35000;
      if (t == "flat") return 20000;
      if (t == "pg") return 9000;
      if (t == "room") return 7000;
      if (t == "penthouse") return 55000;
    }

    if (loc == "bangalore") {
      if (t == "apartment") return 24000;
      if (t == "studio") return 14000;
      if (t == "villa") return 45000;
      if (t == "flat") return 25000;
      if (t == "pg") return 10000;
      if (t == "room") return 8000;
      if (t == "penthouse") return 70000;
    }

    if (loc == "mumbai") {
      if (t == "apartment") return 32000;
      if (t == "studio") return 18000;
      if (t == "villa") return 60000;
      if (t == "flat") return 35000;
      if (t == "penthouse") return 90000;
      if (t == "pg") return 14000;
      if (t == "room") return 12000;
    }

    if (loc == "pune") {
      if (t == "apartment") return 18000;
      if (t == "studio") return 12000;
      if (t == "villa") return 32000;
      if (t == "flat") return 20000;
      if (t == "pg") return 9000;
      if (t == "room") return 7000;
      if (t == "penthouse") return 45000;
    }

    if (loc == "coimbatore") {
      if (t == "apartment") return 14000;
      if (t == "studio") return 9000;
      if (t == "villa") return 24000;
      if (t == "flat") return 15000;
      if (t == "pg") return 7000;
      if (t == "room") return 6000;
      if (t == "penthouse") return 32000;
    }

    if (loc == "hyderabad") {
      if (t == "apartment") return 22000;
      if (t == "studio") return 13000;
      if (t == "villa") return 38000;
      if (t == "flat") return 24000;
      if (t == "pg") return 9000;
      if (t == "room") return 7000;
      if (t == "penthouse") return 50000;
    }

    return 18000;
  }
}