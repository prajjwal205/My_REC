import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RatingWidget extends StatefulWidget {
  final String vendorId;

  const RatingWidget({super.key, required this.vendorId});

  @override
  State<RatingWidget> createState() => _RatingWidgetState();
}

class _RatingWidgetState extends State<RatingWidget> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  double _averageRating = 0.0;
  int _ratingCount = 0;
  double _userRating = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    try {
      final ratingsRef = _firestore
          .collection('market_vendors')
          .doc(widget.vendorId)
          .collection('ratings');

      final snapshot = await ratingsRef.get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _averageRating = 0.0;
          _ratingCount = 0;
          _loading = false;
        });
        return;
      }

      double total = 0;
      for (var doc in snapshot.docs) {
        total += (doc['rating'] as num).toDouble();
      }

      final avg = total / snapshot.docs.length;

      final user = _auth.currentUser;
      double userRating = 0.0;

      if (user != null) {
        final userDoc = await ratingsRef.doc(user.uid).get();
        if (userDoc.exists) {
          userRating = (userDoc['rating'] as num).toDouble();
        }
      }

      setState(() {
        _averageRating = avg;
        _ratingCount = snapshot.docs.length;
        _userRating = userRating;
        _loading = false;
      });
    } catch (e) {
      if (kDebugMode) log("Error loading ratings: $e");
      setState(() => _loading = false);
    }
  }

  Future<void> _submitRating(double rating) async {
    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must be logged in to rate.")),
      );
      return;
    }

    try {
      await _firestore
          .collection('market_vendors')
          .doc(widget.vendorId)
          .collection('ratings')
          .doc(user.uid)
          .set({
        'userId': user.uid,
        'rating': rating,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _loadRatings();
    } catch (e) {
      if (kDebugMode) log("Error submitting rating: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.star, color: Colors.amber[700], size: 22),
            const SizedBox(width: 4),
            Text(
              _averageRating.toStringAsFixed(1),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              "($_ratingCount ratings)",
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Row(
          children: List.generate(5, (index) {
            final starValue = index + 1;
            final isSelected = starValue <= _userRating;

            return IconButton(
              icon: Icon(
                isSelected ? Icons.star : Icons.star_border,
                color: Colors.amber[700],
                size: 28,
              ),
              onPressed: () => _submitRating(starValue.toDouble()),
            );
          }),
        ),
      ],
    );
  }
}
