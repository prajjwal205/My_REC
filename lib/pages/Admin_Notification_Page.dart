import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminNotificationPage extends StatefulWidget {
  const AdminNotificationPage({super.key});

  @override
  State<AdminNotificationPage> createState() => _AdminNotificationPageState();
}

class _AdminNotificationPageState extends State<AdminNotificationPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? selectedVendorId;
  String? notificationTitle;
  String? notificationBody;
  String? imageUrl;

  bool isLoading = false;
  List<DocumentSnapshot> vendors = [];

  @override
  void initState() {
    super.initState();
    fetchVendors();
  }

  Future<void> fetchVendors() async {
    final snapshot = await _firestore.collection('market_vendors').get();
    setState(() => vendors = snapshot.docs);
  }

  Future<void> sendNotification(String type) async {
    if (notificationBody == null || notificationBody!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Message cannot be empty")),
      );
      return;
    }

    setState(() => isLoading = true);

    Map<String, dynamic> payload = {
      "to": "/topics/all_users",

      "notification": {
        "title": notificationTitle ?? "New Update!",
        "body": notificationBody!,
      },

      "data": {}
    };

    // ⭐ CASE 1: Notification for a specific vendor
    if (type == "vendor" && selectedVendorId != null) {
      final vendorDoc =
      vendors.firstWhere((v) => v.id == selectedVendorId!);
      final data = vendorDoc.data() as Map<String, dynamic>;

      payload["data"] = {
        "type": "vendor",
        "vendorId": vendorDoc.id,
        "name": data["name"],
        "description": data["description"],
        "imageUrl": imageUrl ?? data["imageUrl"],
      };
    }

    // ⭐ CASE 2: Common notification → Open HomePage
    if (type == "common") {
      payload["data"] = {
        "type": "common",
        "imageUrl": imageUrl ?? "",
      };
    }

    // ---------------- SEND TO FCM ------------------
    final serverKey = "PASTE_YOUR_FCM_SERVER_KEY_HERE";

    final res = await http.post(
      Uri.parse("https://fcm.googleapis.com/fcm/send"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "key=$serverKey",
      },
      body: jsonEncode(payload),
    );

    setState(() => isLoading = false);

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Notification Sent Successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${res.body}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("SDC Admin – Notifications"),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---------------- Vendor Dropdown ----------------
            const Text("Select Vendor",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Choose Shop or Restaurant",
                border: OutlineInputBorder(),
              ),
              value: selectedVendorId,
              items: vendors.map((v) {
                final data = v.data() as Map<String, dynamic>;
                return DropdownMenuItem(
                  value: v.id,
                  child: Text("${data['name']} (${data['category']})"),
                );
              }).toList(),
              onChanged: (val) => setState(() => selectedVendorId = val),
            ),

            const SizedBox(height: 20),

            // ---------------- Title ----------------
            TextField(
              decoration: const InputDecoration(
                labelText: "Notification Title",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => notificationTitle = v,
            ),

            const SizedBox(height: 10),

            // ---------------- Message ----------------
            TextField(
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => notificationBody = v,
            ),

            const SizedBox(height: 10),

            // ---------------- Image URL ----------------
            TextField(
              decoration: const InputDecoration(
                labelText: "Optional: Image URL",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => imageUrl = v,
            ),

            const SizedBox(height: 25),

            // ---------------- Buttons ----------------
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text("Vendor Notification"),
                  onPressed: isLoading ? null : () => sendNotification("vendor"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[800],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.04, vertical: 14),
                  ),
                ),

                ElevatedButton.icon(
                  icon: const Icon(Icons.home),
                  label: const Text("Common Notification"),
                  onPressed: isLoading ? null : () => sendNotification("common"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.04, vertical: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
