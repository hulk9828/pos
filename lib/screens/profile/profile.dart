import 'package:delivery_person_app/screens/auth/sign_in.dart';
import 'package:delivery_person_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  // Profile data
  String name = 'Loading...';
  String email = 'Loading...';
  String phone = 'Loading...';
  String address = 'Loading...';
  String? profileImageUrl; // Optional profile image URL

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // Load profile data from API
  Future<void> _loadProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? ''; // Retrieve token
      final driverId = prefs.getString('driverId')??'';

      print("Profile data");
      print(token);
      print(driverId);
      if (token.isEmpty) {
        throw Exception('No auth token found. Please log in again.');
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/drivers/$driverId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("data");
        print(data);
        setState(() {
          // Adjust these fields based on the actual API response structure
          name = data['driver_name'] ?? 'John Doe';
          email = data['driver_email'] ?? 'john.doe@example.com';
          phone = data['driver_mobile_number'] ?? '+91 98765 43210';
          address = data['driver_nationality'] ?? '123, Main Street, Bangalore, India';
          // profileImageUrl = data['profile_image'] ?? 'https://via.placeholder.com/150';
        });

        // Optionally save to SharedPreferences for offline access
        // await prefs.setString('name', name);
        // await prefs.setString('email', email);
        // await prefs.setString('phone', phone);
        // await prefs.setString('address', address);
        if (profileImageUrl != null) {
          await prefs.setString('profile_image', profileImageUrl!);
        }
      } else {
        throw Exception('Failed to load profile: ${response.statusCode}');
      }
    } catch (e) {
      // Handle errors (e.g., network issues, invalid token)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
        // Fallback to SharedPreferences data if available
        // final prefs = await SharedPreferences.getInstance();
        // setState(() {
        //   name = prefs.getString('name') ?? 'John Doe';
        //   email = prefs.getString('email') ?? 'john.doe@example.com';
        //   phone = prefs.getString('phone') ?? '+91 98765 43210';
        //   address = prefs.getString('address') ?? '123, Main Street, Bangalore, India';
        //   profileImageUrl = prefs.getString('profile_image') ?? 'https://via.placeholder.com/150';
        // });
      }
    }
  }

  // Logout function to clear SharedPreferences and navigate to SignIn
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all stored preferences
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SignIn()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Card
            Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(profileImageUrl ?? ''),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    Text(
                      'Name: $name',
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Email: $email',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Phone: $phone',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Nationality: $address',
                      style: const TextStyle(fontSize: 16.0),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}