import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void showSettingsPage(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text("Ustawienia"),
          titleSpacing: 0.0,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          toolbarHeight: 48.0,
          shadowColor: Theme.of(context).colorScheme.shadow,
          elevation: 4.0,
          surfaceTintColor: Color(0x00000000),
        ),
        body: const SettingsForm(),
      ),
    ),
  );
}

class SettingsForm extends StatefulWidget {
  const SettingsForm({super.key});

  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController();
  String _biologicalSex = 'male';

  @override
  void dispose() {
    _weightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  double? _parseWeight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed < 20 || parsed > 300) return null;
    return parsed;
  }

  int? _parseAge(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 18 || parsed > 120) return null;
    return parsed;
  }

  void _saveSettings() {
    if (_formKey.currentState?.validate() ?? false) {
      final weight = _parseWeight(_weightController.text)!;
      final age = _parseAge(_ageController.text)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Zapisano: ${weight} kg, $age lat, ${_biologicalSex == 'male' ? 'Mężczyzna' : 'Kobieta'}",
          ),
        ),
      );

      Navigator.of(
        context,
      ).pop({'weightKg': weight, 'age': age, 'biologicalSex': _biologicalSex});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text(
              "Dane do obliczeń",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            const Text("Płeć"),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'male',
                  label: Text("Mężczyzna"),
                  icon: Icon(Icons.male_rounded),
                ),
                ButtonSegment(
                  value: 'female',
                  label: Text("Kobieta"),
                  icon: Icon(Icons.female_rounded),
                ),
              ],
              selected: {_biologicalSex},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _biologicalSex = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelText: "Waga",
                hintText: "np. 75",
                suffixIcon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text("kg")],
                  ),
                ),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Podaj wagę";
                }
                if (_parseWeight(value) == null) {
                  return "Wprowadź poprawną wagę (20–300 kg)";
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 3. Wiek
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: "Wiek",
                hintText: "np. 21",
                suffixIcon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text("lat")],
                  ),
                ),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Podaj wiek";
                }
                if (_parseAge(value) == null) {
                  return "Wprowadź poprawny wiek (18–120 lat)";
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            FilledButton(
              onPressed: _saveSettings,
              child: const Text("Zapisz ustawienia"),
            ),
          ],
        ),
      ),
    );
  }
}
