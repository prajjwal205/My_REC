import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UploadResourcePage extends StatefulWidget {
  final String resourceType; // e.g., "CT Paper", "Resume", "Notes"

  const UploadResourcePage({super.key, required this.resourceType});

  @override
  State<UploadResourcePage> createState() => _UploadResourcePageState();
}

class _UploadResourcePageState extends State<UploadResourcePage> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _titleController = TextEditingController();
  final _linkController = TextEditingController(); // 🔗 New link field

  final List<String> _years = ['1st', '2nd', '3rd', '4th'];
  final List<String> _branches = ['Common', 'IT', 'EE', 'ME'];
  final List<String> _ctTypes = ['CT1 Paper', 'CT2 Paper']; // 🔹 New CT Type options

  String? _selectedYear;
  String? _selectedBranch;
  String? _selectedCtType; // 🔹 Store CT1/CT2 selection
  bool _isLoading = false;
  String _statusMessage = "";

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    _subjectController.dispose();
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _uploadResource() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _statusMessage = "Submitting resource...";
    });

    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _statusMessage = "Error: Not logged in.";
      });
      return;
    }

    try {
      // Prepare Firestore document
      final resourceData = {
        'resourceType': widget.resourceType,
        'year': _selectedYear,
        'branch': _selectedBranch,
        if (widget.resourceType == "CT Paper") 'ctType': _selectedCtType, // 🔹 Added CT filter
        if (widget.resourceType == "CT Paper" || widget.resourceType == "Notes")
          'subject': _subjectController.text.trim(),
        if (widget.resourceType == "Resume")
          'title': _titleController.text.trim(),
        'driveLink': _linkController.text.trim(), // 🔗 Save link
        'uploadedByUid': user.uid,
        'uploadedAt': FieldValue.serverTimestamp(),
        'status': 'approved',
      };

      await _firestore.collection('academic_resources').add(resourceData);

      setState(() {
        _isLoading = false;
        _statusMessage = "${widget.resourceType} link submitted successfully!";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_statusMessage), backgroundColor: Colors.green),
      );

      // Return to previous page
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = "Error: ${e.toString()}";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_statusMessage), backgroundColor: Colors.red),
      );
    }
  }

  bool _isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasAbsolutePath && (uri.isScheme('https') || uri.isScheme('http'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Upload ${widget.resourceType} Link"),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Submit a ${widget.resourceType} link",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Paste the Google Drive or external link below.",
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),

              // --- Year Dropdown ---
              DropdownButtonFormField<String>(
                value: _selectedYear,
                decoration: const InputDecoration(
                  labelText: "Year *",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
                items: _years.map((y) => DropdownMenuItem(value: y, child: Text(y))).toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedYear = v;
                    if (v == '1st') _selectedBranch = 'Common';
                    else if (_selectedBranch == 'Common') _selectedBranch = null;
                  });
                },
                validator: (v) => v == null ? "Please select year" : null,
              ),
              const SizedBox(height: 20),

              // --- Branch Dropdown ---
              DropdownButtonFormField<String>(
                value: _selectedBranch,
                decoration: const InputDecoration(
                  labelText: "Branch *",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_tree),
                ),
                items: _branches.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: _selectedYear == '1st'
                    ? null
                    : (v) => setState(() => _selectedBranch = v),
                validator: (v) => v == null ? "Please select branch" : null,
              ),
              const SizedBox(height: 20),

              // --- 🔹 CT1/CT2 Dropdown (only for CT Papers) ---
              if (widget.resourceType == "CT Paper")
                DropdownButtonFormField<String>(
                  value: _selectedCtType,
                  decoration: const InputDecoration(
                    labelText: "CT Type *",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  items: _ctTypes.map((ct) => DropdownMenuItem(value: ct, child: Text(ct))).toList(),
                  onChanged: (v) => setState(() => _selectedCtType = v),
                  validator: (v) => v == null ? "Please select CT type" : null,
                ),
              if (widget.resourceType == "CT Paper") const SizedBox(height: 20),

              // --- Subject (if CT Paper or Notes) ---
              if (widget.resourceType == "CT Paper" || widget.resourceType == "Notes")
                TextFormField(
                  controller: _subjectController,
                  decoration: const InputDecoration(
                    labelText: "Subject *",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.subject),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? "Enter subject" : null,
                ),

              // --- Title (if Resume) ---
              if (widget.resourceType == "Resume")
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: "Title *",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? "Enter title" : null,
                ),

              const SizedBox(height: 20),

              // --- 🔗 Drive Link Input ---
              TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: "Google Drive Link *",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Please paste the file link";
                  } else if (!_isValidUrl(value.trim())) {
                    return "Enter a valid URL";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 40),

              // --- Submit Button ---
              ElevatedButton(
                onPressed: _isLoading ? null : _uploadResource,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueGrey[800],
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit Link"),
              ),

              if (_statusMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Center(
                    child: Text(
                      _statusMessage,
                      style: TextStyle(
                        color: _statusMessage.startsWith("Error")
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
