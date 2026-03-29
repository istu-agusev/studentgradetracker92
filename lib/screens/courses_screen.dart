
import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';
import 'assignments_screen.dart';
import 'attendance_screen.dart';

class CoursesScreen extends StatefulWidget {
  final int semesterId;

  const CoursesScreen({super.key, required this.semesterId});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {

  final db = DatabaseService();
  late Future<List<Course>> courses;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    courses = db.query(
      'courses',
      where: 'semester_id=?',
      whereArgs: [widget.semesterId],
    ).then((list) => list.map((e) => Course(
      id: e['id'] as int?,
      semesterId: e['semester_id'] as int,
      name: e['name'] as String,
      code: e['code'] as String? ?? '',
      color: e['color'] as String? ?? '#2196F3',
      instructor: e['instructor'] as String? ?? '',
      credits: e['credits'] as int? ?? 3,
      targetGrade: e['target_grade'] as double? ?? 90,
    )).toList());

    setState(() {});
  }

  void addOrEdit({Course? c}) {

    final nameCtrl = TextEditingController(text: c?.name ?? '');
    final instCtrl = TextEditingController(text: c?.instructor ?? '');
    final credCtrl = TextEditingController(text: c?.credits.toString() ?? '3');
    final targetCtrl = TextEditingController(text: c?.targetGrade.toString() ?? '90');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(c == null ? "Add Course" : "Edit Course"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Course Name"),
            ),

            TextField(
              controller: instCtrl,
              decoration: const InputDecoration(labelText: "Instructor"),
            ),

            TextField(
              controller: credCtrl,
              decoration: const InputDecoration(labelText: "Credits"),
              keyboardType: TextInputType.number,
            ),

            TextField(
              controller: targetCtrl,
              decoration: const InputDecoration(labelText: "Target Grade %"),
              keyboardType: TextInputType.number,
            ),

          ],
        ),
        actions: [

          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          TextButton(
            onPressed: () async {

              final data = {
                'semester_id': widget.semesterId,
                'name': nameCtrl.text,
                'code': nameCtrl.text.length >= 3
                    ? nameCtrl.text.substring(0,3).toUpperCase()
                    : nameCtrl.text.toUpperCase(),
                'color': '#2196F3',
                'instructor': instCtrl.text,
                'credits': int.tryParse(credCtrl.text) ?? 3,
                'target_grade': double.tryParse(targetCtrl.text) ?? 90,
              };

              if (c == null) {
                await db.insert('courses', data);
              } else {
                await db.update('courses', data, c.id!);
              }

              if (!mounted) return;

              Navigator.pop(context);
              load();
            },
            child: Text(c == null ? "Add" : "Save"),
          ),

        ],
      ),
    );
  }

  void delete(Course c) async {

    await db.delete('courses', c.id!);
    load();
  }

  double calculateGPA(List<Course> list) {

    if (list.isEmpty) return 0;

    double total = 0;
    double credits = 0;

    for (var c in list) {
      total += c.targetGrade * c.credits;
      credits += c.credits;
    }

    return (total / credits) / 25;
  }

  Widget statistics(List<Course> list) {

    final gpa = calculateGPA(list);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            const Text(
              "Semester Statistics",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text("Courses: ${list.length}"),
            Text("Estimated GPA: ${gpa.toStringAsFixed(2)} / 4.0"),

          ],
        ),
      ),
    );
  }

  Color parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(title: const Text("Courses")),

      floatingActionButton: FloatingActionButton(
        onPressed: () => addOrEdit(),
        child: const Icon(Icons.add),
      ),

      body: FutureBuilder<List<Course>>(

        future: courses,

        builder: (context, snap) {

          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final list = snap.data!;

          return Column(

            children: [

              statistics(list),

              Expanded(
                child: ListView.builder(

                  itemCount: list.length,

                  itemBuilder: (context, i) {

                    final c = list[i];

                    return ListTile(

                      leading: CircleAvatar(
                        backgroundColor: parseColor(c.color),
                        child: Text(c.code),
                      ),

                      title: Text(c.name),

                      subtitle: Text(
                        "${c.instructor} • Credits: ${c.credits} • Target: ${c.targetGrade}%",
                      ),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AssignmentsScreen(courseId: c.id!),
                          ),
                        );
                      },

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [

                          IconButton(
                            icon: const Icon(Icons.bar_chart),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AttendanceScreen(courseId: c.id!),
                                ),
                              );
                            },
                          ),

                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => addOrEdit(c: c),
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => delete(c),
                          ),

                        ],
                      ),

                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
