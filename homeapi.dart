import 'package:flutter/material.dart';
import 'package:flutter_app/api/serviceapi.dart';

class CricketHomePage extends StatefulWidget {
  const CricketHomePage({super.key});

  @override
  _CricketHomePageState createState() => _CricketHomePageState();
}

class _CricketHomePageState extends State<CricketHomePage> {
  late Future<List<dynamic>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture = CricketService.fetchUpcomingMatches();
  }

  // 🔔 Show bottom sheet to set reminder
  void _showReminderOption(BuildContext context, dynamic match) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Set Reminder for ${match['name']}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Match between ${match['teamInfo'][0]['name']} and ${match['teamInfo'][1]['name']}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Text(
                'Date: ${match['date'] ?? 'N/A'}\nVenue: ${match['venue'] ?? 'Unknown Venue'}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Reminder set for ${match['name']} ✅'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  // 🔧 Here you can integrate Hive / notifications
                  // Example:
                  // ReminderService.saveMatchReminder(match);
                  // NotificationService.scheduleReminder(match['date']);
                },
                icon: const Icon(Icons.alarm),
                label: const Text('Set Reminder'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMatchCard(dynamic match) {
    final teamA = match['teamInfo'][0];
    final teamB = match['teamInfo'][1];
    final matchName = match['name'] ?? 'Match';
    final venue = match['venue'] ?? 'Unknown Venue';
    final date = match['date'] ?? '';
    final status = match['status'] ?? '';

    return GestureDetector(
      onTap: () =>
          _showReminderOption(context, match), // 👈 Tap to set reminder
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        shadowColor: Colors.grey.shade300,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Match Name
              Text(
                matchName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Teams Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Team A
                  Expanded(
                    child: Column(
                      children: [
                        Image.network(
                          teamA['img'],
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          child: Text(
                            teamA['shortname'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Text(
                    'VS',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  // Team B
                  Expanded(
                    child: Column(
                      children: [
                        Image.network(
                          teamB['img'],
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          child: Text(
                            teamB['shortname'] ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Venue & Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Venue: $venue',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Date: $date',
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: status.toLowerCase().contains('not started')
                      ? Colors.orange.shade100
                      : status.toLowerCase().contains('live')
                      ? Colors.green.shade100
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: status.toLowerCase().contains('not started')
                        ? Colors.orange.shade800
                        : status.toLowerCase().contains('live')
                        ? Colors.green.shade800
                        : Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🏏 Upcoming Cricket Matches',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.teal,
        centerTitle: true,
        elevation: 4,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const Center(child: Text('No upcoming matches found.'));
          }

          final matches = snapshot.data!;
          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) => _buildMatchCard(matches[index]),
          );
        },
      ),
    );
  }
}
