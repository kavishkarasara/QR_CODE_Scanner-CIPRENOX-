import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String? scannedData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    scannedData = ModalRoute.of(context)?.settings.arguments as String?;
  }

  Future<void> _saveToHistory(String data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('scan_history', [data]);
  }

  void _copyToClipboard() {
    if (scannedData != null) {
      Clipboard.setData(ClipboardData(text: scannedData!));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
    }
  }

  void _shareResult() {
    if (scannedData != null) {
      Share.share(scannedData!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF020B14), Color(0xFF0F1E33)],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 50),
            Text(
              'DECRYPTED DATA',
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF24F6FF),
                shadows: [
                  Shadow(
                    blurRadius: 5,
                    color: const Color(0xFF24F6FF),
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A2239),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFF24F6FF),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF24F6FF).withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SingleChildScrollView(
                      child: Text(
                        scannedData ?? 'No data',
                        style: GoogleFonts.orbitron(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/scanner');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2DD477),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Scan Again',
                      style: GoogleFonts.orbitron(color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (scannedData != null) {
                        try {
                          final response = await http.post(
                            Uri.parse(
                              'http://10.11.4.227:5000/dashboard/mark-attendance',
                            ),
                            headers: {'Content-Type': 'application/json'},
                            body: jsonEncode({'qrCode': scannedData}),
                          );

                          if (response.statusCode == 200) {
                            final data = jsonDecode(response.body);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  data['message'] ??
                                      'Attendance marked successfully!',
                                ),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          } else {
                            final errorData = jsonDecode(response.body);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  errorData['message'] ??
                                      'Failed to mark attendance',
                                ),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Network error. Please try again.'),
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A2239),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Register',
                      style: GoogleFonts.orbitron(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
