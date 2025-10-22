import 'package:flutter/material.dart';
import '../models/event_model.dart';
import 'package:provider/provider.dart';
import '../view_models/event_view_model.dart';
import '../services/notification_service.dart';

class EventDetailView extends StatelessWidget {
  final Event event;

  const EventDetailView({super.key, required this.event});

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} • '
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Event',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Are you sure you want to delete this event?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete'),
            onPressed: () async {
              final vm = Provider.of<EventViewModel>(context, listen: false);
              vm.deleteEvent(event);
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // back to HomeView
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showTimerDialog(BuildContext context) async {
    int? minutes;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Set Timer Reminder"),
        content: TextField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: "Hour from now",
            hintText: "Enter number of hours",
          ),
          onChanged: (value) {
            minutes = int.tryParse(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Set"),
          ),
        ],
      ),
    );

    if (minutes != null && minutes! > 0) {
      final scheduledTime = DateTime.now().add(Duration(minutes: minutes!));

      // Schedule notification using your service
      await NotificationService.scheduleNotification(
        event.copyWith(dateTime: scheduledTime),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Reminder set for $minutes minutes from now!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGlobal = event.isGlobal;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Gradient Header
            Container(
              height: screenHeight * 0.28,
              width: screenWidth,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isGlobal
                      ? [Colors.blue.shade400, Colors.blue.shade700]
                      : [Colors.green.shade400, Colors.green.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back + Delete Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white),
                            onPressed: () => _confirmDelete(context),
                            tooltip: 'Delete Event',
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            formatDateTime(event.dateTime),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            isGlobal ? Icons.public : Icons.person,
                            size: 18,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isGlobal
                                ? "Global Event (Admin)"
                                : "Personal Event",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Body Details
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.description,
                                color: Colors.teal,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Description",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            event.description.isNotEmpty
                                ? event.description
                                : "No description provided.",
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Timer Reminder Card
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _showTimerDialog(context),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.alarm, color: Colors.orange),
                        title: const Text("Set Timer Reminder"),
                        subtitle: const Text("Tap to set reminder in minutes"),
                      ),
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
