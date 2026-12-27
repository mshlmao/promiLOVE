import 'drink_entry.dart';

class DrinkLog {
  final List<DrinkEntry> entries = [];

  void addEntry(DrinkEntry entry) {
    entries.add(entry);
  }
}

final DrinkLog drinkLog = DrinkLog();