double convertTemperature(double value, {required bool fromCelsius}) {
  if (!value.isFinite ||
      (fromCelsius && value < -273.15) ||
      (!fromCelsius && value < -459.67)) {
    throw ArgumentError.value(
      value,
      'value',
      'Температура ниже абсолютного нуля',
    );
  }
  return fromCelsius ? value * 9 / 5 + 32 : (value - 32) * 5 / 9;
}
