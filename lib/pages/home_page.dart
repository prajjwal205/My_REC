import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdc/components/event_carousel.dart';
import 'package:sdc/components/contacts_section.dart';
import 'package:sdc/pages/Admin_Notification_Page.dart';
import 'package:sdc/pages/academic_resources_page.dart';
import 'package:sdc/pages/clubs_page.dart';
import 'package:sdc/pages/logout_page.dart';
import 'package:sdc/pages/market_page.dart';
import 'package:sdc/pages/profile_page.dart';
import 'package:sdc/pages/sports_directory_page.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser!;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String userName = "";
  String userYear = "";
  String userBranch = "";
  String userRole = "user"; // default

  bool _isBlinking = true;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _fetchUserData();

    // Blinking animation
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _isBlinking = !_isBlinking;
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  // Fetch Firebase user data
  Future<void> _fetchUserData() async {
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!mounted) return;

      if (doc.exists) {
        setState(() {
          userName = doc['name'] ?? "Student";
          userYear = doc['year'] ?? "Year ?";
          userBranch = doc['branch'] ?? "Branch ?";
          userRole = doc['role'] ?? "user";
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error fetching user data")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text("Exit App"),
            content: const Text("Are you sure you want to exit the app?"),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("No")),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Yes")),
            ],
          ),
        );

        if (shouldExit == true) SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.blueGrey[900],
          elevation: 0,
          title: Row(
            children: [
              Image.asset(
                'lib/assets/images/clg_logo.png',
                height: size.height * 0.05,
                width: size.width * 0.12,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),

              // USER NAME FROM PROFILE PAGE
              Flexible(
                child: AnimatedOpacity(
                  opacity: userName.isEmpty
                      ? (_isBlinking ? 1.0 : 0.3)
                      : 1.0,
                  duration: const Duration(milliseconds: 600),
                  child: Text(
                    userName.isNotEmpty ? userName : "Edit Profile ->",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            // ADMIN ICON ONLY FOR ADMINS
            if (userRole == "admin")
              IconButton(
                icon: const Icon(Icons.admin_panel_settings, color: Colors.yellow),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminNotificationPage()),
                  );
                },
              ),

            // PROFILE ICON ALWAYS
            IconButton(
              icon: const Icon(Icons.account_circle, color: Colors.white),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
                _fetchUserData(); // Refresh
              },
            ),

    PopupMenuButton<String>(
    icon: const Icon(Icons.more_vert, color: Colors.white),
    color: Colors.white,
    onSelected: (value) {
    if (value == 'logout') {
    Navigator.of(context).push(
    MaterialPageRoute(builder: (context) => const LogoutPage()),
    );
    }
    else if (value == 'share') {
    // Share the app link
    Share.share(
    'Hey! Check out our college app: https://yourapp.web.app',
    subject: 'Download our App',
    );
    }
    else if (value == 'feedback') {
    // Navigate to feedback page OR open Google Form
    launchUrl(
    Uri.parse("https://forms.gle/your-google-form-link"),
    mode: LaunchMode.externalApplication,
    );
    }
    },
    itemBuilder: (context) => const [
    PopupMenuItem(
    value: 'share',
    child: Text('Share App'),
    ),
    PopupMenuItem(
    value: 'logout',
    child: Text('Logout'),
    ),
    ],
    )
]
    ),

        // BODY
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.05,
            vertical: 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EventCarousel(),
              const SizedBox(height: 8),



              Row(
                children: [
                  // IF YEAR or BRANCH IS MISSING → Show edit icon
                  if (userYear.isEmpty || userBranch.isEmpty)
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfilePage()),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.edit, color: Colors.black87, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              "Complete Profile",
                              style: TextStyle(
                                fontSize: size.width * 0.038,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else

                  // ELSE SHOW BOTH DECORATIVE CHIPS
                  Row(
                    children: [
                      // YEAR CHIP
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary.withOpacity(0.55),
                              Theme.of(context).colorScheme.primary.withOpacity(0.85),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.school_outlined,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              "Year: $userYear",
                              style: TextStyle(
                                fontSize: size.width * 0.038,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // BRANCH CHIP
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.secondary.withOpacity(0.85),
                              Theme.of(context).colorScheme.secondary.withOpacity(0.55),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.secondary.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_tree_outlined,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              "Branch: $userBranch",
                              style: TextStyle(
                                fontSize: size.width * 0.038,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),





            const SizedBox(height: 16),
              _buildQuickAccessGrid(size),
              const ContactsSection(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- GRID --------------------
  Widget _buildQuickAccessGrid(Size size) {
    return GridView.count(
      crossAxisCount: size.width < 600 ? 2 : 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: [
        _buildCard(
          icon: Icons.description,
          title: "Study Resources",
          subtitle: "View & download papers",
          color: Colors.blue.shade100,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AcademicResourcesPage()),
          ),
        ),
        _buildCard(
          icon: Icons.group,
          title: "Clubs",
          subtitle: "Explore college clubs",
          color: Colors.amber,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ClubsPage()),
          ),
        ),
        _buildCard(
          icon: Icons.shopping_bag_outlined,
          title: "Atarra Market",
          subtitle: "Best shops info",
          color: Colors.pink.shade100,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MarketPage()),
          ),
        ),
        _buildCard(
          icon: Icons.sports_cricket,
          title: "Sports",
          subtitle: "College Sports",
          color: Colors.green.shade100,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SportsDirectoryPage()),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color,
              radius: 24,
              child: Icon(icon, color: Colors.black, size: 28),
            ),
            const SizedBox(height: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
