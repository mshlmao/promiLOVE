import 'dart:math';

import 'drink_log.dart';
import 'user_settings.dart';


// Uses Watson formula (1981)
class BacCalculator {
  // smart ass magic numbers from the formula
  static const double _bloodWaterContent = 0.8065; 
  static const double _eliminationRatePerHour = 0.15; // prmiles per hour

  final DrinkLog drinkLog;

  const BacCalculator({required this.drinkLog});

  double _calculateTbwLiters() {
    final weight = userSettings.weightKg!;
    final height = userSettings.heightCm!;
    final age = userSettings.age!;

    if (userSettings.biologicalSex == 'male') {
      return 2.447 - (0.09156 * age) + (0.1074 * height) + (0.3362 * weight);
    } else {
      return -2.097 + (0.1069 * height) + (0.2466 * weight);
    }
  }

  // returns an aprox. of bac, offsetMinuts < 0 - past, offsetMinutes > 0 - future
  double calculateBac({int offsetMinutes = 0}) {
    final targetTime = DateTime.now().add(Duration(minutes: offsetMinutes));
    return calculateBacAt(targetTime);
  }

  // returns an aprox. of bac at specified DateTime
  double calculateBacAt(DateTime time) {
    if (!userSettings.isComplete) {
      throw StateError("Brak danych użytkownika w ustawieniach.");
    }

    final tbw = _calculateTbwLiters();
    if (tbw <= 0) {
      throw StateError("Nieprawidłowe dane użytkownika do obliczenia TBW.");
    }

    final relevantEntries = drinkLog.entries
        .where((entry) => !entry.timeOfDrink.isAfter(time))
        .toList()
      ..sort((a, b) => a.timeOfDrink.compareTo(b.timeOfDrink));

    if (relevantEntries.isEmpty) {
      return 0.0;
    }

    double bac = 0.0;
    DateTime lastTime = relevantEntries.first.timeOfDrink;

    for (final entry in relevantEntries) {
      final elapsedHours = entry.timeOfDrink.difference(lastTime).inSeconds / 3600.0;
      bac = max(0.0, bac - _eliminationRatePerHour * elapsedHours);
      bac += (entry.alcoholAmountGrams * _bloodWaterContent) / tbw;
      lastTime = entry.timeOfDrink;
    }

    final remainingHours = time.difference(lastTime).inSeconds / 3600.0;
    bac = max(0.0, bac - _eliminationRatePerHour * remainingHours);

    return bac;
  }
}

final BacCalculator bacCalculator = BacCalculator(drinkLog: drinkLog);