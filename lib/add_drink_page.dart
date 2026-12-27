import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'drink_entry.dart';
import 'drink_log.dart';
import 'drink_type.dart';

void _showPresetSizesSheet(BuildContext context, DrinkType drink) {
  final customAmountController = TextEditingController();

  void addDrinkAndClose(BuildContext sheetContext, double volume) {
    drinkLog.addEntry(
      DrinkEntry(
        drinkType: drink,
        volume: volume,
        timeOfDrink: DateTime.now(),
      ),
    );
    Navigator.of(sheetContext).pop(); // Zamknięcie bottom sheeta
    Navigator.of(context).pop();      // Powrót do ekranu głównego
  }

  void submitCustomAmount(BuildContext sheetContext) {
    final volume = double.tryParse(customAmountController.text);
    if (volume != null && volume > 0) {
      addDrinkAndClose(sheetContext, volume);
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16.0,
            0.0,
            16.0,
            24.0 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(drink.iconData, size: 28.0),
                  const SizedBox(width: 12.0),
                  Text(
                    drink.name,
                    style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Wrap(
                spacing: 12.0,
                runSpacing: 12.0,
                children: drink.presetSizes.map((size) {
                  final formattedSize = size % 1 == 0
                      ? size.toInt().toString()
                      : size.toString();
                  return FilledButton.tonal(
                    onPressed: () => addDrinkAndClose(sheetContext, size),
                    child: Text("$formattedSize ml"),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20.0),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: customAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: const InputDecoration(
                        labelText: "Inna ilość",
                        suffixText: "ml",
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => submitCustomAmount(sheetContext),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  FilledButton(
                    onPressed: () => submitCustomAmount(sheetContext),
                    child: const Text("Dodaj"),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showAddDrinkPage(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text("Dodaj napój"),
          titleSpacing: 0.0,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          toolbarHeight: 48.0,
          shadowColor: Theme.of(context).colorScheme.shadow,
          elevation: 4.0,
          surfaceTintColor: const Color(0x00000000),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: defaultDrinkTypes.length,
          itemBuilder: (context, index) {
            final drink = defaultDrinkTypes[index];
            final alcoholPercent = (drink.alcoholContent * 100).toStringAsFixed(
              (drink.alcoholContent * 100) % 1 == 0 ? 0 : 1,
            );

            return Card(
              margin: const EdgeInsets.only(bottom: 12.0),
              child: ListTile(
                leading: Icon(drink.iconData, size: 32.0),
                title: Text(
                  drink.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Zawartość alkoholu: $alcoholPercent%"),
                onTap: () => _showPresetSizesSheet(context, drink),
              ),
            );
          },
        ),
      ),
    ),
  );
}