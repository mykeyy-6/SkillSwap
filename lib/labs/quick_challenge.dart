// ignore_for_file: avoid_print

void main() {
  const numbers = [10, 25, 30, 7, 50];
  int count = 0;

  print('Numbers greater than 20:');
  for (final number in numbers) {
    if (number > 20) {
      print(number);
      count++;
    }
  }

  print('Total count > 20: $count');
}
