import 'package:flutter/material.dart';

class SimpleShopCard extends StatelessWidget {
  final String name;
  final String imageUrl;
  final VoidCallback onContactTap;
  final VoidCallback onKnowMoreTap;

  const SimpleShopCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.onContactTap,
    required this.onKnowMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // 🔹 Responsive scaling factors
    double buttonHeight = screenHeight * 0.045;
    double fontSize = screenWidth * 0.028;
    double iconSize = screenWidth * 0.035;
    double cardPadding = screenWidth * 0.025;

    return Card(

      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias, // Ensures image respects rounded corners
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // --- 🖼️ Shop Image ---
          Expanded(
            flex: 3,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2));
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.storefront,
                    color: Colors.grey,
                    size: 45,
                  ),
                );
              },
            ),
          ),

          // --- 🏪 Shop Info ---
          Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shop Name
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                // --- 🔘 Know More Button ---
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onKnowMoreTap,
                    icon: Icon(Icons.double_arrow_outlined, size: iconSize),
                    label: Text(
                      "Know More",
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey[900],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: buttonHeight * 0.10,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
