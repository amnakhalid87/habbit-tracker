import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habbit_tracker/Data/db_helper.dart';
import 'package:table_calendar/table_calendar.dart';
import '../utils/colors.dart';

class HomeScreen extends StatefulWidget {
  final String userEmail;
  const HomeScreen({super.key, required this.userEmail});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _hobbies = [];
  Map<int, bool> _doneStatus = {};
  List<DateTime> _doneDates = [];

  @override
  void initState() {
    super.initState();
    _loadAllHobbies();
  }

  Future<void> _loadAllHobbies() async {
    final hobbies = await DBHelper.getHobbies(widget.userEmail);
    setState(() {
      _hobbies = hobbies;
    });

    await _loadDoneStatusForDate(DateTime.now());
    await _loadDoneDates();
  }

  Future<void> _loadDoneStatusForDate(DateTime date) async {
    final status = await DBHelper.getHobbyStatusForDate(
      date.toIso8601String().split('T')[0],
    );
    setState(() {
      _doneStatus = status;
    });
  }

  Future<void> _loadDoneDates() async {
    final dates = await DBHelper.getDoneDates();
    setState(() {
      _doneDates = dates.map((d) => DateTime.parse(d)).toList();
    });
  }

  bool _isHobbyDone(DateTime day) {
    return _doneDates.any(
      (d) => d.year == day.year && d.month == day.month && d.day == day.day,
    );
  }

  Future<void> _toggleDone(int hobbyId, bool isDone) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    await DBHelper.updateHobbyStatus(hobbyId, today, isDone);
    await _loadDoneStatusForDate(DateTime.now());
    await _loadDoneDates();
  }

  void _addHobbyDialog() {
    String hobbyName = '';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Add Hobby',
          style: GoogleFonts.poppins(
            fontSize: 18,
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          decoration: const InputDecoration(hintText: 'Enter hobby name'),
          onChanged: (value) => hobbyName = value,
        ),
        actions: [
          TextButton(
            onPressed: () async {
              if (hobbyName.isNotEmpty) {
                await DBHelper.insertHobby(widget.userEmail, hobbyName);
                await _loadAllHobbies();
                await _loadDoneStatusForDate(DateTime.now());
              }
              Navigator.pop(context);
            },
            child: Text(
              'Add',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('My Hobbies'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _addHobbyDialog),
        ],
      ),
      body: Column(
        children: [
          TableCalendar(
            focusedDay: DateTime.now(),
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                border: Border.all(color: AppColors.primary, width: 2),
                shape: BoxShape.circle,
              ),
            ),
            selectedDayPredicate: (day) {
              return _isHobbyDone(day);
            },
            onDaySelected: (_, __) {},
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: _hobbies.length,
              itemBuilder: (context, index) {
                final hobby = _hobbies[index];
                final isDone = _doneStatus[hobby['id']] ?? false;
                return CheckboxListTile(
                  title: Text(hobby['name']),
                  value: isDone,
                  onChanged: (val) {
                    if (val != null) {
                      _toggleDone(hobby['id'], val);
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
