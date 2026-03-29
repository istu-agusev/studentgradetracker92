import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class AssignmentsScreen extends StatefulWidget {
  final int courseId;
  const AssignmentsScreen({super.key, required this.courseId});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  final db = DatabaseService();
  late Future<List<Assignment>> assignments;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    assignments = db.query('assignments', where: 'course_id=?', whereArgs: [widget.courseId])
        .then((list) => list.map((e) => Assignment(
      id: e['id'] as int?,
      courseId: e['course_id'] as int,
      name: e['name'] as String,
      type: e['type'] as String? ?? 'homework',
      weight: e['weight'] as double? ?? 0,
      maxScore: e['max_score'] as double? ?? 0,
      earnedScore: e['earned_score'] as double? ?? 0,
      dueDate: e['due_date'] as String? ?? '',
    )).toList());
    setState(() {});
  }

  void addOrEdit({Assignment? a}) {
    final nameCtrl = TextEditingController(text: a?.name ?? '');
    final typeCtrl = TextEditingController(text: a?.type ?? 'homework');
    final weightCtrl = TextEditingController(text: a?.weight.toString() ?? '');
    final maxCtrl = TextEditingController(text: a?.maxScore.toString() ?? '');
    final earnedCtrl = TextEditingController(text: a?.earnedScore.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(a==null ? "Add Assignment" : "Edit Assignment"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: "Type")),
            TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: "Weight %"), keyboardType: TextInputType.number),
            TextField(controller: maxCtrl, decoration: const InputDecoration(labelText: "Max Score"), keyboardType: TextInputType.number),
            TextField(controller: earnedCtrl, decoration: const InputDecoration(labelText: "Earned Score"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final data = {
                'course_id': widget.courseId,
                'name': nameCtrl.text,
                'type': typeCtrl.text,
                'weight': double.tryParse(weightCtrl.text) ?? 0,
                'max_score': double.tryParse(maxCtrl.text) ?? 0,
                'earned_score': double.tryParse(earnedCtrl.text) ?? 0,
                'due_date': DateTime.now().toIso8601String()
              };
              if(a==null) {
                await db.insert('assignments', data);
              } else {
                await db.update('assignments', data, a.id!);
              }
              if (!mounted) return;
              Navigator.pop(context);
              load();
            },
            child: Text(a==null ? "Add" : "Save"),
          )
        ],
      ),
    );
  }

  void delete(Assignment a) async {
    await db.delete('assignments', a.id!);
    load();
  }

  Widget whatIfScenario(List<Assignment> list) {
    double current = list.fold(0.0, (prev, a){
      if(a.maxScore==0) return prev;
      return prev + (a.earnedScore / a.maxScore) * a.weight;
    });
    double remainingWeight = 100 - list.fold(0.0, (prev, a) => prev + a.weight);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Current Weighted Grade: ${current.toStringAsFixed(2)}%"),
          Text("Remaining Weight: ${remainingWeight.toStringAsFixed(2)}%"),
          Text("What-if: Enter hypothetical score to see impact on grade"),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Assignments")),
      floatingActionButton: FloatingActionButton(
        onPressed: ()=>addOrEdit(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Assignment>>(
        future: assignments,
        builder: (context,snap){
          if(!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if(list.isEmpty) return const Center(child: Text("No assignments"));

          return ListView.builder(
            itemCount: list.length+1,
            itemBuilder: (context,index){
              if(index==list.length) return whatIfScenario(list);
              final a = list[index];
              return ListTile(
                title: Text(a.name),
                subtitle: Text("${a.earnedScore} / ${a.maxScore} (${a.weight}%)"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: ()=>addOrEdit(a:a)),
                    IconButton(icon: const Icon(Icons.delete), onPressed: ()=>delete(a)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}