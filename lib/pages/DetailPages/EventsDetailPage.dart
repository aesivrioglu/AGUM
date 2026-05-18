import 'package:comp202/pages/homescreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class EventCreatorApp extends StatelessWidget {
  const EventCreatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Events App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const EventControllerPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class EventControllerPage extends StatefulWidget {
  const EventControllerPage({super.key});

  @override
  State<EventControllerPage> createState() => _EventControllerPageState();
}

class _EventControllerPageState extends State<EventControllerPage> {
  final String createEventUrl = 'http://10.31.19.70/localconnect/create_event.php';
  final String getEventsUrl = 'http://10.31.19.70/localconnect/get_events.php';

  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateTimeController = TextEditingController();

  List _events = [];

  final format = DateFormat("yyyy-MM-dd HH:mm:ss");

  @override
  void initState() {
    super.initState();
    _fetchEvents();
  }

  Future<void> _fetchEvents() async {
    final response = await http.get(Uri.parse(getEventsUrl));
    if (response.statusCode == 200) {
      setState(() {
        _events = json.decode(response.body);
      });
    } else {
      throw Exception('Failed to load events');
    }
  }

  Future<void> _pickDateTime() async {
    DateTime? currentValue;
    if (_dateTimeController.text.isNotEmpty) {
      try {
        currentValue = format.parse(_dateTimeController.text);
      } catch (_) {}
    }

    if (!mounted) return;
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      initialDate: currentValue ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentValue ?? DateTime.now()),
    );

    final combined = time == null
        ? date
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
    _dateTimeController.text = format.format(combined);
  }

  Future<void> addEvent() async {
    final String eventName = _eventNameController.text;
    final String description = _descriptionController.text;
    final String dateTime = _dateTimeController.text;

    final response = await http.post(
      Uri.parse(createEventUrl),
      body: {
        'event_name': eventName,
        'description': description,
        'data_time': dateTime,
      },
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['success']) {
        _fetchEvents();
        _eventNameController.clear();
        _descriptionController.clear();
        _dateTimeController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event created successfully')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(responseData['message'])));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create event')));
      throw Exception('Failed to create event');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Controller'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.grey[200],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create New Event',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextField(
                    controller: _eventNameController,
                    decoration: const InputDecoration(labelText: 'Event Name'),
                  ),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  GestureDetector(
                    onTap: _pickDateTime,
                    child: AbsorbPointer(
                      child: TextField(
                        controller: _dateTimeController,
                        decoration: const InputDecoration(labelText: 'Date Time'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: addEvent,
                    child: const Text('Create Event'),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recorded Events',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _events.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_events[index]['event_name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(_events[index]['description']),
                              Text(_events[index]['data_time'],
                                  style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
