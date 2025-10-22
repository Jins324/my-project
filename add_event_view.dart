import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_models/event_view_model.dart';

class AddEventView extends StatefulWidget {
  const AddEventView({super.key});

  @override
  State<AddEventView> createState() => _AddEventViewState();
}

class _AddEventViewState extends State<AddEventView> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isGlobal = false;

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<EventViewModel>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Event')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Select Date & Time: '),
                TextButton(
                  child: Text('${_selectedDate.toLocal()}'.split('.')[0]),
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (pickedDate != null) {
                      final pickedTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(_selectedDate),
                      );
                      if (pickedTime != null) {
                        setState(() {
                          _selectedDate = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                        });
                      }
                    }
                  },
                ),
              ],
            ),
            Row(
              children: [
                const Text('Global Event (Admin only)'),
                Switch(
                  value: _isGlobal,
                  onChanged: (val) => setState(() => _isGlobal = val),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              child: const Text('Add Event'),
              onPressed: () {
                if (_titleController.text.isEmpty) return;
                vm.addEvent(
                  _titleController.text,
                  _descController.text,
                  _selectedDate,
                  isGlobal: _isGlobal,
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
