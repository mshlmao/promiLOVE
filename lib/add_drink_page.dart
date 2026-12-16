import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void showAddDrinkPage(BuildContext context){
  final formKey = GlobalKey<FormState>();
  final volumeController = TextEditingController();
  Navigator.of(context).push(
    MaterialPageRoute(
       builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text("Dodaj napój"),
          titleSpacing: 0.0,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          toolbarHeight: 48.0,
          shadowColor: Theme.of(context).colorScheme.shadow,
          elevation: 4.0,
          surfaceTintColor: Color(0x00000000),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: formKey,
              child:  Column(
                mainAxisAlignment: .center,
                children: [
                  Text("tu bedzie ekran wyboru napojów do dodania"),
                  const SizedBox(height: 20),
                        TextFormField(
                          controller: volumeController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: "Niestandardowa porcja",
                            suffixText: "ml",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Podaj objętość";
                            }
                            final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
                            if (parsed == null || parsed <= 0) {
                              return "Wprowadź poprawną liczbę";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              final volume = double.parse(volumeController.text.trim().replaceAll(',', '.'));
                              Navigator.of(context).pop(volume);
                            }
                          },
                          child: const Text("Zatwierdź"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }