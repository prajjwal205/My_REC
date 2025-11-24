import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ClubsPage extends StatefulWidget {
  const ClubsPage({super.key});

  @override
  State<ClubsPage> createState() => _ClubsPageState();
}

class _ClubsPageState extends State<ClubsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, Map<String, List<Map<String, String>>>> _clubsData = {};
  List<String> _allClubsList = [];
  bool _isLoading = true;
  String? _selectedClub;

  final List<String> _yearOrder = ["4th", "3rd", "2nd", "1st"];

  @override
  void initState() {
    super.initState();
    _fetchClubParticipants();
  }

  Future<void> _fetchClubParticipants() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final usersSnapshot = await _firestore.collection('users').get();

      Map<String, Map<String, List<Map<String, String>>>> tempClubsData = {};
      Set<String> uniqueClubs = {};

      for (var userDoc in usersSnapshot.docs) {
        final userData = userDoc.data();
        final String? name = userData['name'];
        final String? branch = userData['branch'];
        final String? year = userData['year'];
        final String? address = userData['address'];
        final List<dynamic>? selectedClubs = userData['selectedClubs'];

        if (name != null && branch != null && year != null && selectedClubs != null && selectedClubs.isNotEmpty) {
          final studentInfo = {
            'name': name,
            'branch': branch,
            'address': (address != null && address.isNotEmpty) ? address : 'No address provided',
          };

          for (var club in selectedClubs) {
            String clubName = club.toString();
            uniqueClubs.add(clubName);
            tempClubsData.putIfAbsent(clubName, () => {});
            tempClubsData[clubName]!.putIfAbsent(year, () => []);
            tempClubsData[clubName]![year]!.add(studentInfo);
          }
        }
      }

      if (mounted) {
        setState(() {
          _clubsData = tempClubsData;
          _allClubsList = uniqueClubs.toList()..sort();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching club data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 800; // Responsive breakpoint

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Clubs Directory"),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allClubsList.isEmpty
          ? const Center(child: Text("No club participation data found."))
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 8, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResponsiveClubsGrid(width),
            const SizedBox(height: 12),
            const Divider(thickness: 1),
            const SizedBox(height: 8),
            _selectedClub == null
                ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  "Click on Club to see members.",
                  style: TextStyle(color: Colors.grey[800], fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            )
                : _buildParticipantDisplay(isWide),
          ],
        ),
      ),
    );
  }

  /// 🔹 Responsive Grid Layout
  Widget _buildResponsiveClubsGrid(double width) {
    int crossAxisCount;
    if (width > 1200) {
      crossAxisCount = 6;
    } else if (width > 900) {
      crossAxisCount = 5;
    } else if (width > 600) {
      crossAxisCount = 4;
    } else if (width > 400) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 3;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _allClubsList.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final clubName = _allClubsList[index];
        final isSelected = _selectedClub == clubName;

        return InkWell(
          onTap: () => setState(() => _selectedClub = isSelected ? null : clubName),
          borderRadius: BorderRadius.circular(10),
          splashColor: Colors.blueGrey.withOpacity(0.2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? Colors.blueGrey[700]! : Colors.grey[400]!,
                      width: isSelected ? 3 : 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(1, 1)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      _getClubImagePath(clubName),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                clubName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: width > 700 ? 14 : 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.blueGrey[800] : Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  /// 🔹 Participants List Display
  Widget _buildParticipantDisplay(bool isWide) {
    final participantsByYear = _clubsData[_selectedClub!];
    if (participantsByYear == null || participantsByYear.isEmpty) {
      return Center(child: Text("No members found for $_selectedClub."));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Members of $_selectedClub",
          style: TextStyle(
            fontSize: isWide ? 20 : 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey[900],
          ),
        ),
        const SizedBox(height: 10),
        ..._buildParticipantList(participantsByYear, isWide),
      ],
    );
  }

  List<Widget> _buildParticipantList(
      Map<String, List<Map<String, String>>>? participantsByYear, bool isWide) {
    if (participantsByYear == null || participantsByYear.isEmpty) {
      return [const Padding(padding: EdgeInsets.all(8.0), child: Text("No members found."))];
    }

    List<Widget> yearWidgets = [];

    for (String year in _yearOrder) {
      if (participantsByYear.containsKey(year) && participantsByYear[year]!.isNotEmpty) {
        yearWidgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              "$year Year",
              style: TextStyle(
                fontSize: isWide ? 16 : 14,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey[800],
              ),
            ),
          ),
        );

        yearWidgets.addAll(participantsByYear[year]!.map((student) {
          String subtitleText = student['branch']!;
          if (student['address'] != 'No address provided') {
            subtitleText += " - ${student['address']}";
          }

          return ListTile(
            dense: true,
            leading: const Icon(Icons.person_outline, color: Colors.blueGrey, size: 22),
            title: Text(student['name']!, style: TextStyle(fontSize: isWide ? 15 : 13)),
            subtitle: Text(
              subtitleText,
              style: TextStyle(fontSize: isWide ? 13 : 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            visualDensity: VisualDensity.compact,
          );
        }).toList());
        yearWidgets.add(const Divider(height: 10));
      }
    }

    if (yearWidgets.isNotEmpty && yearWidgets.last is Divider) {
      yearWidgets.removeLast();
    }
    yearWidgets.add(const SizedBox(height: 20));

    return yearWidgets;
  }

  /// 🔹 Club Image Mapping
  String _getClubImagePath(String clubName) {
    final lower = clubName.toLowerCase();

    if (lower.contains('sdc')) return 'lib/assets/images/sdc.png';
    if (lower.contains('iot')) return 'lib/assets/images/iot.jpg';
    if (lower.contains('iic')) return 'lib/assets/images/iic.png';
    if (lower.contains('wdc')) return 'lib/assets/images/web_dev.png';
    if (lower.contains('lcc')) return 'lib/assets/images/lcc.png';
    if (lower.contains('media club')) return 'lib/assets/images/media_club.png';
    if (lower.contains('ieee')) return 'lib/assets/images/ieee.png';
    if (lower.contains('mdac')) return 'lib/assets/images/mdac.png';
    if (lower.contains('vigyan club')) return 'lib/assets/images/vigyan.png';
    return 'lib/assets/images/default_club.png';
  }
}
