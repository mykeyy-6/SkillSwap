// ignore_for_file: avoid_print

class Student {
  Student({
    required this.id,
    required this.name,
    required this.gpa,
    this.specialization,
  });

  final String id;
  final String name;
  final double gpa;
  final String? specialization;

  String get standing {
    if (gpa >= 3.5) return 'Honors';
    if (gpa >= 2.5) return 'Good Standing';
    return 'Needs Support';
  }
}

void main() {
  final students = <Student>[
    Student(id: 'CS-101', name: 'Ahmed Hassan', gpa: 3.8, specialization: 'Computer Science'),
    Student(id: 'SE-102', name: 'Sara Ashraf', gpa: 3.4, specialization: 'Software Engineering'),
    Student(id: 'AI-103', name: 'Omar Tarek', gpa: 2.3),
  ];

  final Map<String, Student> studentDirectory = {
    for (final student in students) student.id: student,
  };

  print('=== SkillSwap Student Management Report ===');
  for (final entry in studentDirectory.entries) {
    final student = entry.value;
    final track = student.specialization ?? 'Undeclared CS Track';
    print(
      '${entry.key} | ${student.name} | Track: $track | '
      'GPA: ${student.gpa.toStringAsFixed(2)} | Status: ${student.standing}',
    );
  }
}
