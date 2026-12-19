// ignore_for_file: avoid_print

void showStudentInfo({
  required String name,
  required int age,
  required String grade,
}) {
  print('--- Student Info ---');
  print('Name: $name');
  print('Age: $age');
  print('Grade: $grade');
}

void main() {
  const studentName = 'Ahmed Hassan';
  const studentAge = 20;
  const studentGrade = 'A';

  showStudentInfo(
    name: studentName,
    age: studentAge,
    grade: studentGrade,
  );
}
