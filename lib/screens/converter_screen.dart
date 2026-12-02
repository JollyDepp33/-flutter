import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/weather_storage.dart';
import '../models/temperature_converter.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});
  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final controller = TextEditingController();
  final storage = WeatherStorage();
  bool fromCelsius = true;
  bool busy = false;
  String? result;
  String? error;
  List<String> history = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final values = await storage.loadCalculations();
      if (mounted) setState(() => history = values);
    } catch (_) {
      if (mounted) setState(() => error = 'Не удалось прочитать историю');
    }
  }

  Future<void> convert() async {
    final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
    if (value == null ||
        !value.isFinite ||
        (fromCelsius && value < -273.15) ||
        (!fromCelsius && value < -459.67)) {
      setState(() => error = 'Введите допустимую температуру');
      return;
    }
    final converted = convertTemperature(value, fromCelsius: fromCelsius);
    final entry =
        '${value.toStringAsFixed(1)} °${fromCelsius ? 'C' : 'F'} = ${converted.toStringAsFixed(1)} °${fromCelsius ? 'F' : 'C'}';
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await storage.addCalculation(entry);
      final values = await storage.loadCalculations();
      if (mounted) {
        setState(() {
          result = entry;
          history = values;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          result = entry;
          error = 'Расчёт выполнен, но история не сохранилась';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Конвертер температур')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
          ],
          decoration: InputDecoration(
            labelText: fromCelsius ? 'Температура, °C' : 'Температура, °F',
            border: const OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          title: Text(fromCelsius ? '°C → °F' : '°F → °C'),
          value: fromCelsius,
          onChanged: busy
              ? null
              : (value) => setState(() {
                  fromCelsius = value;
                  result = null;
                  error = null;
                }),
        ),
        FilledButton(
          onPressed: busy ? null : convert,
          child: const Text('Перевести и сохранить'),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (result != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              result!,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        const SizedBox(height: 20),
        Text('История расчётов', style: Theme.of(context).textTheme.titleLarge),
        if (history.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('История пока пуста'),
          ),
        for (final entry in history)
          ListTile(leading: const Icon(Icons.history), title: Text(entry)),
      ],
    ),
  );
}
