import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/weather_storage.dart';
import '../models/weather.dart';
import '../requests/weather_api.dart';

class WeatherState {
  const WeatherState({
    this.current,
    this.history = const [],
    this.apiKey = '',
    this.loading = false,
    this.error,
  });
  final Weather? current;
  final List<Weather> history;
  final String apiKey;
  final bool loading;
  final String? error;
}

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._api, this._storage) : super(const WeatherState());
  final WeatherApi _api;
  final WeatherStorage _storage;

  Future<void> restore() async {
    try {
      final key = await _storage.loadApiKey();
      final history = await _storage.loadHistory();
      if (!isClosed) {
        emit(
          WeatherState(
            apiKey: key,
            history: history,
            current: history.firstOrNull,
          ),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(WeatherState(error: 'Не удалось прочитать историю: $error'));
      }
    }
  }

  Future<void> search(String city, String key) async {
    if (city.trim().isEmpty || key.trim().isEmpty) {
      emit(
        WeatherState(
          current: state.current,
          history: state.history,
          apiKey: key,
          error: 'Введите город и ключ OpenWeatherMap',
        ),
      );
      return;
    }
    emit(
      WeatherState(
        current: state.current,
        history: state.history,
        apiKey: key,
        loading: true,
      ),
    );
    try {
      final weather = await _api.load(city, key);
      await _storage.saveApiKey(key);
      await _storage.addWeather(weather);
      final history = await _storage.loadHistory();
      if (!isClosed) {
        emit(WeatherState(current: weather, history: history, apiKey: key));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          WeatherState(
            current: state.current,
            history: state.history,
            apiKey: key,
            error: error.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _api.close();
    return super.close();
  }
}
