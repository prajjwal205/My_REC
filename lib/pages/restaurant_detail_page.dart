import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sdc/components/rating_widget.dart';
import 'package:sdc/components/shop_image_carousel.dart';
import 'package:url_launcher/url_launcher.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String vendorId; // Firestore document ID
  final String restaurantName;
  final String restaurantWhatsApp;

  const RestaurantDetailPage({
    super.key,
    required this.vendorId,
    required this.restaurantName,
    required this.restaurantWhatsApp,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _menuItems = [];
  bool _isLoading = true;
  double _rating = 0.0;
  String? _mapUrl;
  List<dynamic> _bestFor = [];
  String _description = '';
  String _imageUrl = '';

  @override
  void initState() {
    super.initState();
    _fetchRestaurantDetails();
    _fetchMenu();
  }

  // ✅ Fixed restaurant details fetch function
  Future<void> _fetchRestaurantDetails() async {
    try {
      final doc =
      await _firestore.collection('market_vendors').doc(widget.vendorId).get();

      if (doc.exists) {
        final data = doc.data()!;

        // ✅ Safely handle rating (string or number)
        // RatingWidget(vendorId: widget.vendorId);


    setState(() {
          _description = data['description'] ?? 'No description available.';
          _imageUrl = data['imageUrl'] ?? '';
          _mapUrl = data['mapUrl'];
          _bestFor = data['bestFor'] ?? [];
        });
      }
    } catch (e) {
      print("Error fetching shop details");
    }
  }

  // ✅ Fixed menu fetching function
  Future<void> _fetchMenu() async {
    try {
      final snapshot = await _firestore
          .collection('market_vendors')
          .doc(widget.vendorId) // ✅ use dynamic vendorId
          .collection('menu_items')
          .get();

      print("Menu documents found: ${snapshot.docs.length}");

      setState(() {
        _menuItems = snapshot.docs.map((doc) => doc.data()).toList();
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching menu");
      setState(() => _isLoading = false);
    }
  }

  void _orderOnWhatsApp(String itemName, String price) async {
    String phone = widget.restaurantWhatsApp.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No WhatsApp number provided.")),
      );
      return;
    }

    if (!phone.startsWith('+')) phone = '+91$phone';

    final String message =
        "Hello ${widget.restaurantName}, I would like to order:\n\n$itemName (₹$price)\n\nFrom the SDC App";

    final Uri whatsappUri = Uri.parse("whatsapp://send?phone=$phone&text=${Uri.encodeComponent(message)}");
    final Uri webFallback = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(message)}");

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        // ✅ If WhatsApp not installed, open WhatsApp Web fallback
        await launchUrl(webFallback, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print("Error launching WhatsApp: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to open WhatsApp or WhatsApp Web.")),
      );
    }
  }



  void _launchMap() async {
    if (_mapUrl == null || _mapUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Map location not available.")),
      );
      return;
    }

    final Uri mapUri = Uri.parse(_mapUrl!);
    if (await canLaunchUrl(mapUri)) {
      await launchUrl(mapUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open Maps.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.restaurantName),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼️ Carousel
            ShopImageCarousel(vendorId: widget.vendorId),
            const SizedBox(height: 20),

            // 🏠 Name + Rating + Directions
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.restaurantName,
                        style: TextStyle(
                          fontSize: screenWidth * 0.055,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // ⭐ Rating widget directly under restaurant name
                      RatingWidget(vendorId: widget.vendorId),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _launchMap,
                  icon: const Icon(Icons.directions, size: 16),
                  label: const Text("Directions"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[800],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 📝 Description
            Text(
              _description,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 15),

            // 🍽️ Best For Section
            if (_bestFor.isNotEmpty) ...[
              const Text(
                "Best For",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: _bestFor
                    .map((item) => Chip(
                  label: Text(item.toString(),
                      style:
                      const TextStyle(color: Colors.white)),
                  backgroundColor: Colors.blueGrey[700],
                ))
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],

            // 🍕 Menu Section
            Text(
              "Menu",
              style: TextStyle(
                fontSize: screenWidth * 0.045,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[900],
              ),
            ),
            const SizedBox(height: 10),

            _menuItems.isEmpty
                ? const Text("No menu items available.")
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _menuItems.length,
              itemBuilder: (context, index) {
                final item = _menuItems[index];
                final itemName = item['itemName'] ?? 'Unnamed Dish';
                final description = item['description'] ?? 'No description.';
                final price = item['price'] ?? 'N/A';
                final imageUrl = item['imageUrl'] ?? '';

                final screenWidth = MediaQuery.of(context).size.width;
                final screenHeight = MediaQuery.of(context).size.height;

                double fontSize = screenWidth * 0.032;
                double buttonFontSize = screenWidth * 0.028;
                double imageSize = screenWidth * 0.15; // 60px approx on phones
                double buttonHeight = screenHeight * 0.038;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // --- 🖼️ Dish Image ---
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            width: imageSize,
                            height: imageSize,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported, size: 45),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // --- 📋 Dish Info ---
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                itemName,
                                style: TextStyle(
                                  fontSize: fontSize + 2,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: fontSize - 1,
                                  color: Colors.black54,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "₹$price",
                                style: TextStyle(
                                  fontSize: fontSize +1,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // --- 💬 Book Button ---
                        SizedBox(
                          height: buttonHeight,
                          child: ElevatedButton(
                            onPressed: () =>
                                _orderOnWhatsApp(itemName, price.toString()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[600],
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.025,
                              ),
                              textStyle: TextStyle(
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.bold,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text("Book"),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),


            const SizedBox(height: 30),

            // 💬 Contact on WhatsApp
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _orderOnWhatsApp("General Inquiry", ""),
                icon: const Icon(Icons.chat_bubble_outline_outlined),
                label: const Text("Contact on WhatsApp"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[600],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.08,
                    vertical: screenHeight * 0.018,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
