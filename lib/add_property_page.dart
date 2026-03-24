import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddPropertyPage extends StatefulWidget {
  const AddPropertyPage({super.key});

  @override
  State<AddPropertyPage> createState() => _AddPropertyPageState();
}

class _AddPropertyPageState extends State<AddPropertyPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bhkController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();
  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _ownerController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();

  String selectedStatus = "Available";
  String selectedFurnishing = "Semi-Furnished";
  String selectedType = "Apartment";
  bool verified = true;

  @override
  void dispose() {
    _titleController.dispose();
    _bhkController.dispose();
    _locationController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _rentController.dispose();
    _imageController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _saveProperty() async {
    if (!_formKey.currentState!.validate()) return;

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String? existingData = prefs.getString("user_added_houses");
    List<dynamic> houses = existingData != null ? json.decode(existingData) : [];

    final Map<String, dynamic> newHouse = {
      "Title": _titleController.text.trim(),
      "BHK": _bhkController.text.trim(),
      "Location": _locationController.text.trim(),
      "Latitude": double.tryParse(_latitudeController.text.trim()) ?? 0.0,
      "Longitude": double.tryParse(_longitudeController.text.trim()) ?? 0.0,
      "Rent": _rentController.text.trim(),
      "Image_Path": _imageController.text.trim(),
      "Verified": verified,
      "Owner": _ownerController.text.trim(),
      "PhoneNumber": _phoneController.text.trim(),
      "Status": selectedStatus,
      "Rating": _ratingController.text.trim().isEmpty
          ? "4.0"
          : _ratingController.text.trim(),
      "Furnishing": selectedFurnishing,
      "Type": selectedType,
    };

    houses.add(newHouse);

    await prefs.setString("user_added_houses", json.encode(houses));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Property added successfully")),
    );

    Navigator.pop(context, true);
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return "Enter $label";
              }
              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Property"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_titleController, "Title"),
              _buildTextField(_bhkController, "BHK"),
              _buildTextField(_locationController, "Location"),
              _buildTextField(
                _latitudeController,
                "Latitude",
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                _longitudeController,
                "Longitude",
                keyboardType: TextInputType.number,
              ),
              _buildTextField(
                _rentController,
                "Rent",
                keyboardType: TextInputType.number,
              ),
              _buildTextField(_imageController, "Image URL"),
              _buildTextField(_ownerController, "Owner Name"),
              _buildTextField(
                _phoneController,
                "Phone Number",
                keyboardType: TextInputType.phone,
              ),
              _buildTextField(
                _ratingController,
                "Rating",
                keyboardType: TextInputType.number,
                validator: (_) => null,
              ),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: "Status",
                  border: OutlineInputBorder(),
                ),
                items: ["Available", "Booked", "Pending"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedStatus = value!;
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedFurnishing,
                decoration: const InputDecoration(
                  labelText: "Furnishing",
                  border: OutlineInputBorder(),
                ),
                items: ["Fully Furnished", "Semi-Furnished", "Unfurnished"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedFurnishing = value!;
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: "Type",
                  border: OutlineInputBorder(),
                ),
                items: ["Apartment", "Villa", "Flat", "Studio", "PG", "Room"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: verified,
                title: const Text("Verified"),
                onChanged: (value) {
                  setState(() {
                    verified = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProperty,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    "Save Property",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}