import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class AttendanceScreen extends StatefulWidget {
  final int courseId;

  const AttendanceScreen({super.key, required this.courseId});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final db = DatabaseService();
  late Future<List<Attendance>> attendance;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    attendance = db
        .query('attendance',
        where: 'course_id=?', whereArgs: [widget.courseId])
        .then((list) => list
        .map((e) => Attendance(
      id: e['id'] as int?,
      courseId: e['course_id'] as int,
      date: e['date'] as String,
      status: e['status'] as String,
    ))
        .toList());

    setState(() {});
  }

  void add(String status) async {
    await db.insert('attendance', {
      'course_id': widget.courseId,
      'date': DateTime.now().toIso8601String(),
      'status': status
    });

    load();
  }

  double attendanceRate(List<Attendance> list) {
    if (list.isEmpty) return 0;

    int present =
        list.where((a) => a.status == "present").length;

    return present / list.length * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance")),
      body: FutureBuilder<List<Attendance>>(
        future: attendance,
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());

          final list = snap.data!;
          final rate = attendanceRate(list);

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text("Attendance Statistics",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text("Total Classes: ${list.length}"),
                      Text("Attendance Rate: ${rate.toStringAsFixed(1)}%"),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final a = list[i];

                    return ListTile(
                      title: Text(a.status),
                      subtitle: Text(a.date),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                      onPressed: () => add("present"),
                      child: const Text("Present")),
                  ElevatedButton(
                      onPressed: () => add("absent"),
                      child: const Text("Absent")),
                  ElevatedButton(
                      onPressed: () => add("late"),
                      child: const Text("Late")),
                ],
              ),
              const SizedBox(height: 10)
            ],
          );
        },
      ),
    );
  }
}