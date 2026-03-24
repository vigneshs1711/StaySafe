import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'house_data_loader.dart';
import 'house_details_page.dart';
import 'favorite_screen.dart';

class MainHousestock extends StatefulWidget {
  const MainHousestock({super.key});

  @override
  State<MainHousestock> createState() => _MainHousestockState();
}

class _MainHousestockState extends State<MainHousestock> {
  final TextEditingController _searchController = TextEditingController();

  bool isLoading = true;

  List<Map<String, dynamic>> _houseList = [];
  List<Map<String, dynamic>> _filteredHouses = [];

  String selectedLocation = "All";
  String selectedBhk = "All";
  RangeValues selectedBudget = const RangeValues(4000, 100000);
  bool verifiedChecked = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterHouses);
    _loadHouses();
  }

  Future<void> _loadHouses() async {
    try {
      final data = await HouseDataLoader.loadHouseData();

      if (!mounted) return;

      _houseList = List<Map<String, dynamic>>.from(data);
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        _houseList = [];
        _filteredHouses = [];
      });
    }
  }

  void _filterHouses() {
    if (!mounted) return;
    _applyFilters();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();

    final filtered = _houseList.where((house) {
      final title = (house["Title"] ?? "").toString().toLowerCase();
      final location = (house["Location"] ?? "").toString().toLowerCase();
      final bhk = (house["BHK"] ?? "").toString().toLowerCase();
      final rent = double.tryParse(house["Rent"]?.toString() ?? "0") ?? 0;
      final verified = house["Verified"] == true;

      final matchesSearch = "$title $location".contains(query);

      final matchesLocation = selectedLocation == "All"
          ? true
          : location.contains(selectedLocation.toLowerCase());

      final matchesBudget =
          rent >= selectedBudget.start && rent <= selectedBudget.end;

      final matchesBhk = selectedBhk == "All"
          ? true
          : bhk == selectedBhk.toLowerCase() ||
              bhk.contains(selectedBhk.toLowerCase());

      final matchesVerified = verified == verifiedChecked;

      return matchesSearch &&
          matchesLocation &&
          matchesBudget &&
          matchesBhk &&
          matchesVerified;
    }).toList();

    setState(() {
      _filteredHouses = filtered;
      isLoading = false;
    });
  }

  void _openFilterBottomSheet() {
    String tempLocation = selectedLocation;
    String tempBhk = selectedBhk;
    RangeValues tempBudget = selectedBudget;
    bool tempVerified = verifiedChecked;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Icon(Icons.filter_alt, color: Colors.black),
                        SizedBox(width: 8),
                        Text(
                          "Filter Options",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      "Location",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: tempLocation,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        "All",
                        "Chennai",
                        "Bangalore",
                        "Mumbai",
                        "Pune",
                        "Coimbatore",
                        "Hyderabad",
                      ]
                          .map(
                            (loc) => DropdownMenuItem(
                              value: loc,
                              child: Text(loc),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setModalState(() {
                          tempLocation = val!;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    Text(
                      "Budget: ₹${tempBudget.start.toInt()} - ₹${tempBudget.end.toInt()}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    RangeSlider(
                      values: tempBudget,
                      min: 4000,
                      max: 100000,
                      divisions: 24,
                      labels: RangeLabels(
                        "₹${tempBudget.start.toInt()}",
                        "₹${tempBudget.end.toInt()}",
                      ),
                      onChanged: (val) {
                        setModalState(() {
                          tempBudget = val;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "BHK",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: tempBhk,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.home_work_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ["All", "1BHK", "2BHK", "3BHK", "4BHK"]
                          .map(
                            (bhk) => DropdownMenuItem(
                              value: bhk,
                              child: Text(bhk),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setModalState(() {
                          tempBhk = val!;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CheckboxListTile(
                        value: tempVerified,
                        onChanged: (val) {
                          setModalState(() {
                            tempVerified = val ?? false;
                          });
                        },
                        title: Text(
                          tempVerified
                              ? "Verified Properties"
                              : "Not Verified Properties",
                        ),
                        secondary: Icon(
                          tempVerified ? Icons.verified : Icons.warning_amber,
                          color: tempVerified ? Colors.green : Colors.red,
                        ),
                        controlAffinity: ListTileControlAffinity.trailing,
                      ),
                    ),

                    const SizedBox(height: 22),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                tempLocation = "All";
                                tempBhk = "All";
                                tempBudget = const RangeValues(4000, 100000);
                                tempVerified = true;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text("Reset"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                selectedLocation = tempLocation;
                                selectedBhk = tempBhk;
                                selectedBudget = tempBudget;
                                verifiedChecked = tempVerified;
                              });
                              _filterHouses();
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Apply",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "booked":
        return Colors.red;
      case "pending":
        return Colors.orange;
      case "available":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildHouseImage(String imageUrl) {
    if (imageUrl.startsWith("http")) {
      return Image.network(
        imageUrl,
        width: 120,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 120,
          height: 90,
          color: Colors.grey[300],
          child: const Icon(Icons.home, size: 40),
        ),
      );
    } else {
      return Image.asset(
        imageUrl.isNotEmpty ? imageUrl : "assets/Final_Logo.png",
        width: 120,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 120,
          height: 90,
          color: Colors.grey[300],
          child: const Icon(Icons.home, size: 40),
        ),
      );
    }
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: "Search houses...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _filterHouses();
                },
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildFilterIconButton() {
    return InkWell(
      onTap: _openFilterBottomSheet,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        width: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.tune, color: Colors.black),
      ),
    );
  }

  Widget _buildActiveFilterChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (selectedLocation != "All")
          Chip(label: Text("📍 $selectedLocation")),
        if (selectedBhk != "All")
          Chip(label: Text("🏠 $selectedBhk")),
        Chip(
          label: Text(
            "₹${selectedBudget.start.toInt()} - ₹${selectedBudget.end.toInt()}",
          ),
        ),
        Chip(
          label: Text(
            verifiedChecked ? "✅ Verified" : "❌ Not Verified",
          ),
        ),
      ],
    );
  }

  Widget _buildHouseList() {
    if (isLoading) {
      return _buildShimmerList();
    }

    if (_filteredHouses.isEmpty) {
      return const Center(
        child: Text(
          "No houses found!",
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredHouses.length,
      itemBuilder: (context, index) {
        final house = _filteredHouses[index];

        final title = house["Title"]?.toString() ?? "Unknown";
        final location = house["Location"]?.toString() ?? "";
        final rent = house["Rent"]?.toString() ?? "N/A";
        final imageUrl = house["Image_Path"]?.toString() ?? "";
        final isVerified = house["Verified"] == true;
        final status = house["Status"]?.toString() ?? "Available";

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HouseDetailPage(house: house),
              ),
            );
          },
          child: Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              height: 145,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _buildHouseImage(imageUrl),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            if (isVerified)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(
                                  Icons.verified,
                                  color: Colors.green,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          location,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "₹$rent / month",
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildStatusBadge(status),
                      ],                    
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          height: 130,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          "SAFESTAY",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.favorite_border, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FavoritesScreen(),
                  ),
                );
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Row(
              children: [
                Expanded(child: _buildSearchBar()),
                const SizedBox(width: 10),
                _buildFilterIconButton(),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            _buildActiveFilterChips(),
            const SizedBox(height: 10),
            Expanded(child: _buildHouseList()),
          ],
        ),
      ),
    );
  }
}