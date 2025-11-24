import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sdc/components/rating_widget.dart';
import 'package:sdc/components/shop_image_carousel.dart';
import 'package:url_launcher/url_launcher.dart';

class ShopDetailPage extends StatefulWidget {
  final String vendorId;
  final String name;
  final String description;
  final String imageUrl;
  final String? whatsappNumber;

  const ShopDetailPage({
    super.key,
    required this.vendorId,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.whatsappNumber,
  });

  @override
  State<ShopDetailPage> createState() => _ShopDetailPageState();
}

class _ShopDetailPageState extends State<ShopDetailPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _services = [];
  bool _isLoading = true;
  double _rating = 0.0;
  String? _mapUrl;
  List<dynamic> _bestFor = [];


  @override
  void initState() {
    super.initState();
    _fetchShopDetails();
    _fetchServices();
  }

  Future<void> _fetchShopDetails() async {
    try {
      final doc = await _firestore
          .collection('market_vendors')
          .doc(widget.vendorId)
          .get();

      if (doc.exists) {
        final data = doc.data()!; // define data first

        setState(() {
          // ⭐ Safe rating
          final rawRating = data['rating'];
          if (rawRating is int) {
            _rating = rawRating.toDouble();
          } else if (rawRating is double) {
            _rating = rawRating;
          } else if (rawRating is String) {
            _rating = double.tryParse(rawRating) ?? 0.0;
          } else {
            _rating = 0.0;
          }

          _mapUrl = data['mapUrl'];

          // ⭐ FIX: fetch Best For list
          _bestFor = List.from(data['bestFor'] ?? []);
        });
      }
    } catch (e) {
      print("Error fetching shop details: $e");
    }
  }


  Future<void> _fetchServices() async {
    try {
      final snapshot = await _firestore
          .collection('market_vendors')
          .doc(widget.vendorId)
          .collection('services')
          .get();

      setState(() {
        _services = snapshot.docs.map((doc) => doc.data()).toList();
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching services: $e");
      setState(() => _isLoading = false);
    }
  }

  void _launchWhatsApp(BuildContext context) async {
    if (widget.whatsappNumber == null || widget.whatsappNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No WhatsApp number provided.")),
      );
      return;
    }

    String phone = widget.whatsappNumber!.trim();
    if (!phone.startsWith('+')) phone = '+91$phone';

    final String message =
        "Hello ${widget.name}, I found your shop on the REC Banda App!";

    // ✅ Use the native app link
    final Uri whatsappUri = Uri.parse(
        "whatsapp://send?phone=$phone&text=${Uri.encodeComponent(message)}");

    // ✅ Fallback to web if WhatsApp app not found
    final Uri webFallbackUri = Uri.parse(
        "https://wa.me/$phone?text=${Uri.encodeComponent(message)}");

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webFallbackUri)) {
        await launchUrl(webFallbackUri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to open WhatsApp or WhatsApp Web.")),
        );
      }
    } catch (e) {
      print("Error launching WhatsApp: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open WhatsApp.")),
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
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    double titleFont = screenWidth * 0.055;
    double subtitleFont = screenWidth * 0.035;
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // --- Carousel Section ---
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ShopImageCarousel(vendorId: widget.vendorId),
                ),

                const SizedBox(height: 20),

                // ⭐ Rating on Top (Above Best For)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: TextStyle(
                              fontSize: screenWidth * 0.060,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Transform.scale(
                            scale: 0.95,
                            child: RatingWidget(vendorId: widget.vendorId),
                          ),
                        ],
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: _launchMap,
                      icon: const Icon(Icons.directions, size: 16),
                      label: const Text("Directions"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey[800],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.03,
                          vertical: screenHeight * 0.008,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: TextStyle(
                          fontSize: screenWidth * 0.030,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 🍽️ Best For Section (Moved Below Rating)
                if (_bestFor.isNotEmpty) ...[
                  Text(
                    "Best For",
                    style: TextStyle(
                      fontSize: screenWidth * 0.048,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey[900],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bestFor
                        .map(
                          (item) => Chip(
                        label: Text(
                          item.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.035,
                          ),
                        ),
                        backgroundColor: Colors.blueGrey[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // 📝 Shop Description
                Text(
                  widget.description,
                  style: TextStyle(
                    fontSize: screenWidth * 0.040,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 25),

                // 📌 Services Section
                Text(
                  "Available Services",
                  style: TextStyle(
                    fontSize: screenWidth * 0.048,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[900],
                  ),
                ),
                const SizedBox(height: 10),

                _services.isEmpty
                    ? const Text("No services available for this shop.")
                    : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _services.length,
                  itemBuilder: (context, index) {
                    final service = _services[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              service['imageUrl'] ?? '',
                              width: screenWidth * 0.18,
                              height: screenWidth * 0.18,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  service['name'] ?? 'Unnamed Service',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.042,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  service['description'] ?? '',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.034,
                                    color: Colors.black54,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "₹${service['price'] ?? '--'}",
                            style: TextStyle(
                              fontSize: screenWidth * 0.040,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // 💬 WhatsApp Button
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () => _launchWhatsApp(context),
                    icon: const Icon(Icons.chat),
                    label: const Text("Contact on WhatsApp"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.1,
                        vertical: screenHeight * 0.018,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            )

        ),
      ),
    );
  }

}
