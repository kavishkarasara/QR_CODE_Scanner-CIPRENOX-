import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _history = prefs.getStringList('scan_history') ?? [];
    });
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
              'SCAN HISTORY',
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
            const SizedBox(height: 20),
            Expanded(
              child: _history.isEmpty
                  ? Center(
                      child: Text(
                        'No scans yet',
                        style: GoogleFonts.orbitron(
                          fontSize: 18,
                          color: const Color(0xFFC0C6CC),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 5,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A2239),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF24F6FF),
                                width: 1,
                              ),
                            ),
                            child: ListTile(
                              title: Text(
                                _history[index],
                                style: GoogleFonts.orbitron(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                '${index + 1}',
                                style: GoogleFonts.orbitron(
                                  fontSize: 12,
                                  color: const Color(0xFF2DD477),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2DD477),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Back',
                  style: GoogleFonts.orbitron(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
