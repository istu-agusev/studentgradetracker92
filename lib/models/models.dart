class Semester {
  int? id;
  String name;
  String startDate;
  String endDate;
  bool isCurrent;

  Semester({this.id, required this.name, required this.startDate, required this.endDate, this.isCurrent=false});

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'start_date': startDate,
    'end_date': endDate,
    'is_current': isCurrent ? 1 : 0,
  };
}

class Course {
  int? id;
  int semesterId;
  String name;
  String code;
  int credits;
  String instructor;
  String color;
  double targetGrade;

  Course({
    this.id,
    required this.semesterId,
    required this.name,
    required this.code,
    required this.credits,
    required this.instructor,
    required this.color,
    required this.targetGrade,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'semester_id': semesterId,
    'name': name,
    'code': code,
    'credits': credits,
    'instructor': instructor,
    'color': color,
    'target_grade': targetGrade,
  };
}

class Assignment {
  int? id;
  int courseId;
  String name;
  String type;
  double weight;
  double maxScore;
  double earnedScore;
  String dueDate;

  Assignment({
    this.id,
    required this.courseId,
    required this.name,
    required this.type,
    required this.weight,
    required this.maxScore,
    required this.earnedScore,
    required this.dueDate,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'course_id': courseId,
    'name': name,
    'type': type,
    'weight': weight,
    'max_score': maxScore,
    'earned_score': earnedScore,
    'due_date': dueDate,
  };
}

class Attendance {
  int? id;
  int courseId;
  String date;
  String status;

  Attendance({this.id, required this.courseId, required this.date, required this.status});

  Map<String, Object?> toMap() => {
    'id': id,
    'course_id': courseId,
    'date': date,
    'status': status,
  };
}