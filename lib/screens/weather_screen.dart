import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/weather_storage.dart';
import '../requests/weather_api.dart';
import 'weather_cubit.dart';
import 'converter_screen.dart';
import 'developer_screen.dart';
import 'main_screen.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WeatherCubit(WeatherApi(), WeatherStorage())..restore(),
    child: const _WeatherView(),
  );
}

class _WeatherView extends StatefulWidget {
  const _WeatherView();
  @override
  State<_WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<_WeatherView> {
  final cityController = TextEditingController();
  final keyController = TextEditingController();
  bool keyRestored = false;

  @override
  void dispose() {
    cityController.dispose();
    keyController.dispose();
    super.dispose();
  }

  Future<void> openForecast() async {
    final uri = Uri.parse('https://openweathermap.org/');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть сайт прогноза')),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<WeatherCubit, WeatherState>(
    listener: (context, state) {
      if (!keyRestored && state.apiKey.isNotEmpty) {
        keyController.text = state.apiKey;
        keyRestored = true;
      }
    },
    builder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Погода'),
        actions: [
          IconButton(
            tooltip: 'Конвертер',
            icon: const Icon(Icons.thermostat_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConverterScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Разработчик',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DeveloperScreen()),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'bmi') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                );
              }
              if (value == 'site') openForecast();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'site', child: Text('Сайт прогноза')),
              PopupMenuItem(value: 'bmi', child: Text('Калькулятор ИМТ')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: cityController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => context.read<WeatherCubit>().search(
              cityController.text,
              keyController.text,
            ),
            decoration: const InputDecoration(
              labelText: 'Город',
              hintText: 'Например, Чита',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: keyController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Ключ OpenWeatherMap',
              border: OutlineInputBorder(),
              helperText:
                  'Бесплатный ключ можно получить на openweathermap.org',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: state.loading
                ? null
                : () => context.read<WeatherCubit>().search(
                    cityController.text,
                    keyController.text,
                  ),
            icon: const Icon(Icons.search),
            label: const Text('Узнать погоду'),
          ),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                state.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (state.current != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.current!.city,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${state.current!.celsius.toStringAsFixed(1)} °C',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    Text(state.current!.description),
                    Text(
                      'Ощущается как ${state.current!.feelsLike.toStringAsFixed(1)} °C',
                    ),
                    Text('Влажность: ${state.current!.humidity}%'),
                    Text(
                      'Ветер: ${state.current!.windSpeed.toStringAsFixed(1)} м/с',
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'История запросов',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (state.history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('История пока пуста'),
            ),
          for (final item in state.history)
            Card(
              child: ListTile(
                title: Text(
                  '${item.city}: ${item.celsius.toStringAsFixed(1)} °C',
                ),
                subtitle: Text(
                  '${item.description} • ${item.time.day}.${item.time.month}.${item.time.year} ${item.time.hour.toString().padLeft(2, '0')}:${item.time.minute.toString().padLeft(2, '0')}',
                ),
                onTap: () {
                  cityController.text = item.city;
                },
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: openForecast,
            icon: const Icon(Icons.open_in_browser),
            label: const Text('Открыть сайт прогноза'),
          ),
        ],
      ),
    ),
  );
}
