import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'courses_screen.dart';

class SemestersScreen extends StatefulWidget {
  const SemestersScreen({super.key});

  @override
  State<SemestersScreen> createState() => _SemestersScreenState();
}

class _SemestersScreenState extends State<SemestersScreen> {
  final service = DatabaseService();
  late Future<List<Map<String, dynamic>>> semesters;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    semesters = service.query('semesters');
    setState(() {});
  }

  void addSemester() {
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Semester"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: startCtrl, decoration: const InputDecoration(labelText: "Start Date (YYYY-MM-DD)")),
            TextField(controller: endCtrl, decoration: const InputDecoration(labelText: "End Date (YYYY-MM-DD)")),
          ],
        ),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await service.insert('semesters', {
                'name': nameCtrl.text,
                'start_date': startCtrl.text,
                'end_date': endCtrl.text,
                'is_current': 0
              });
              Navigator.pop(context);
              load();
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Semesters")),
      floatingActionButton: FloatingActionButton(onPressed: addSemester, child: const Icon(Icons.add)),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: semesters,
        builder: (context,snapshot){
          if(!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final list = snapshot.data!;
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context,index){
              final sem = list[index];
              return ListTile(
                title: Text(sem['name']),
                subtitle: FutureBuilder<double>(
                    future: service.calculateSemesterGPA(sem['id'] as int),
                    builder: (context,snap){
                      if(!snap.hasData) return const Text("GPA: ...");
                      return Text("GPA: ${snap.data!.toStringAsFixed(2)}");
                    }
                ),
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CoursesScreen(semesterId: sem['id'])));
                },
              );
            },
          );
        },
      ),
    );
  }
}