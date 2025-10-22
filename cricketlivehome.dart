import 'package:flutter/material.dart';
import 'package:flutter_app/api/cricketliveservice.dart';

class CricketLiveHomePage extends StatefulWidget {
  const CricketLiveHomePage({super.key});

  @override
  _CricketLiveHomePageState createState() => _CricketLiveHomePageState();
}

class _CricketLiveHomePageState extends State<CricketLiveHomePage> {
  late Future<List<dynamic>> _liveMatchesFuture;

  @override
  void initState() {
    super.initState();
    _liveMatchesFuture = CricketLiveService.fetchLiveMatches();
  }

  Widget _buildScoreRow(List<dynamic>? score) {
    if (score == null || score.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: score.map((inning) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            '${inning['inning']}: ${inning['r']}/${inning['w']} in ${inning['o']} overs',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMatchCard(dynamic match) {
    final teamA = match['teamInfo'][0];
    final teamB = match['teamInfo'][1];
    final matchName = match['name'] ?? 'Match';
    final venue = match['venue'] ?? 'Unknown Venue';
    final status = match['status'] ?? '';
    final score = match['score'] as List<dynamic>?;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      shadowColor: Colors.grey.shade300,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match name
            Text(
              matchName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Teams row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Image.network(teamA['img'], width: 48, height: 48),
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
                Expanded(
                  child: Column(
                    children: [
                      Image.network(teamB['img'], width: 48, height: 48),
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

            // Venue
            Text(
              'Venue: $venue',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),

            // Live scores
            _buildScoreRow(score),
            const SizedBox(height: 8),

            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: status.toLowerCase().contains('live')
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: status.toLowerCase().contains('live')
                      ? Colors.green.shade800
                      : Colors.orange.shade800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🏏 Live Cricket Matches')),
      body: FutureBuilder<List<dynamic>>(
        future: _liveMatchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const Center(child: Text('No live matches found.'));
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
