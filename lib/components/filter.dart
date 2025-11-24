import 'package:flutter/material.dart';

class Filter extends StatelessWidget {
  final String? selectedYear;
  final String? selectedBranch;
  final String? selectedCtType; // 🔹 For CT1 / CT2
  final List<String> years;
  final List<String> branches;
  final List<String>? ctTypes; // 🔹 For CT Paper filter
  final ValueChanged<String?> onYearChanged;
  final ValueChanged<String?>? onBranchChanged;
  final ValueChanged<String?>? onCtTypeChanged; // 🔹 New callback
  final String? disabledHint;
  final bool showCtType; // 🔹 Only visible for CT Paper tab

  const Filter({
    super.key,
    required this.selectedYear,
    required this.selectedBranch,
    required this.years,
    required this.branches,
    required this.onYearChanged,
    required this.onBranchChanged,
    this.disabledHint,
    this.showCtType = false, // 🔹 default false
    this.ctTypes,
    this.selectedCtType,
    this.onCtTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      color: Colors.grey[200],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Filter Resources",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          // Row for Year + Branch
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedYear,
                  decoration: InputDecoration(
                    labelText: "Year",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  hint: const Text("Select Year"),
                  items: years.map((String year) {
                    return DropdownMenuItem<String>(
                        value: year, child: Text(year));
                  }).toList(),
                  onChanged: onYearChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedBranch,
                  decoration: InputDecoration(
                    labelText: "Branch",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  hint: const Text("Select Branch"),
                  disabledHint:
                  disabledHint != null ? Text(disabledHint!) : null,
                  items: branches.map((String branch) {
                    return DropdownMenuItem<String>(
                        value: branch, child: Text(branch));
                  }).toList(),
                  onChanged: onBranchChanged,
                ),
              ),
            ],
          ),

          // 🔹 Optional CT Type Dropdown (only for CT Paper)
          if (showCtType && ctTypes != null && ctTypes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedCtType,
              decoration: InputDecoration(
                labelText: "CT Type",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                filled: true,
                fillColor: Colors.white,
              ),
              hint: const Text("Select CT Type"),
              items: ctTypes!.map((String type) {
                return DropdownMenuItem<String>(
                    value: type, child: Text(type));
              }).toList(),
              onChanged: onCtTypeChanged,
            ),
          ],
        ],
      ),
    );
  }
}
