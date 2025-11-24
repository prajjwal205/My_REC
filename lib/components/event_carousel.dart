import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// EventCarousel
/// - Listens to `events` collection in Firestore (real-time)
/// - Auto-advances pages every 4 seconds
/// - Uses cached_network_image for smooth image loading and caching
/// - Safe resource cleanup: cancels stream subscription and timer on dispose
/// - No functional changes to your original behavior

class EventCarousel extends StatefulWidget {
  const EventCarousel({super.key});

  @override
  State<EventCarousel> createState() => _EventCarouselState();
}

class _EventCarouselState extends State<EventCarousel> {
  final PageController _eventPageController =
  PageController(viewportFraction: 0.9, initialPage: 0);
  final List<Map<String, dynamic>> _events = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _eventSubscription;
  Timer? _eventTimer;
  int _currentEventPageIndex = 0;

  // Config constants (easy to change)
  static const Duration _autoScrollDuration = Duration(seconds: 4);
  static const Duration _pageAnimateDuration = Duration(milliseconds: 400);
  static const Curve _pageAnimateCurve = Curves.easeInOut;
  static const double _carouselHeightFactor = 0.25;
  static const String _placeholderImage =
      'https://placehold.co/600x300?text=Event';

  @override
  void initState() {
    super.initState();
    _listenToEvents();
  }

  @override
  void dispose() {
    _eventTimer?.cancel();
    _eventSubscription?.cancel();
    _eventPageController.dispose();
    super.dispose();
  }

  // Listen to events in real-time
  void _listenToEvents() {
    // Cancel previous subscription (defensive)
    _eventSubscription?.cancel();

    _eventSubscription = FirebaseFirestore.instance
        .collection('events')
        .snapshots()
        .listen(
          (snapshot) {
        if (!mounted) return;

        final newEvents = snapshot.docs
            .map<Map<String, dynamic>>((doc) => doc.data())
            .toList(growable: false);

        setState(() {
          _events
            ..clear()
            ..addAll(newEvents);
          // reset index if needed
          if (_currentEventPageIndex >= _events.length) {
            _currentEventPageIndex = 0;
            _animateToPageIfNeeded(_currentEventPageIndex);
          }
        });

        if (_events.isNotEmpty) {
          _startEventTimer();
        } else {
          _eventTimer?.cancel();
        }
      },
      onError: (error) {
        if (!mounted) return;
        // Show a discreet SnackBar only in debug mode to avoid disturbing users
        if (kDebugMode) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading events: $error')),
          );
        }
      },
    );
  }

  void _startEventTimer() {
    // Cancel any existing timer and start a new one
    _eventTimer?.cancel();
    _eventTimer = Timer.periodic(_autoScrollDuration, (timer) {
      if (!mounted || _events.isEmpty) {
        timer.cancel();
        return;
      }
      final nextPage = (_currentEventPageIndex + 1) % _events.length;
      _animateToPageIfNeeded(nextPage);
    });
  }

  void _animateToPageIfNeeded(int pageIndex) {
    // Safety checks
    if (!mounted) return;
    if (!_eventPageController.hasClients) return;

    try {
      _eventPageController.animateToPage(
        pageIndex,
        duration: _pageAnimateDuration,
        curve: _pageAnimateCurve,
      );
    } catch (_) {
      // ignore animate errors if controller is disposed between calls
    }
  }

  @override
  Widget build(BuildContext context) {
    final double h = MediaQuery.of(context).size.height;
    final double carouselHeight = h * _carouselHeightFactor;

    if (_events.isEmpty) {
      // If no events currently available, show friendly empty / loading card
      return SizedBox(
        height: carouselHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'No events available',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: carouselHeight,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          PageView.builder(
            controller: _eventPageController,
            itemCount: _events.length,
            onPageChanged: (index) {
              setState(() {
                _currentEventPageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final event = _events[index];
              final imageUrl = (event['imageUrl'] as String?)?.trim() ?? '';
              final title = event['title'] as String? ?? 'Event';

              return Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      // Cached network image with placeholders and error widget
                      CachedNetworkImage(
                        imageUrl: imageUrl.isNotEmpty ? imageUrl : _placeholderImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 42),
                          ),
                        ),
                      ),

                      // Gradient overlay to make title readable
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.72),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.55, 1.0],
                          ),
                        ),
                      ),

                      // Title positioned at bottom
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 18,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            shadows: <Shadow>[
                              Shadow(blurRadius: 2, color: Colors.black87),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Dots indicator
          Positioned(
            bottom: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List<Widget>.generate(_events.length, (index) {
                final bool isActive = index == _currentEventPageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: isActive ? 10.0 : 8.0,
                  height: isActive ? 10.0 : 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    color:
                    isActive ? Colors.white : Colors.white.withOpacity(0.55),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
