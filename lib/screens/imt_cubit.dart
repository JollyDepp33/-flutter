import 'package:flutter_bloc/flutter_bloc.dart';

import 'imt_state.dart';
import '../data/imt_record.dart';
import '../data/imt_storage.dart';

class ImtCubit extends Cubit<ImtState> {
  ImtCubit() : super(const ImtState(isBusy: true));

  final ImtStorage _storage = ImtStorage();

  double? _parseNumber(String value) {
    final text = value.trim().replaceAll(',', '.');

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) {
      return null;
    }

    return double.tryParse(text);
  }

  Future<void> restore() async {
    try {
      final record = await _storage.loadLast();

      if (isClosed) return;

      if (record == null) {
        emit(const ImtState());
        return;
      }

      emit(
        ImtState(
          weightText: record.weightText,
          heightText: record.heightText,
          agreement: record.agreement,
          bmi: record.bmi,
          category: record.category,
          saved: true,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(const ImtState(storageMessage: 'Не удалось восстановить расчёт'));
      }
    }
  }

  void changeWeight(String value) {
    if (state.isBusy) return;
    emit(
      ImtState(
        weightText: value,
        heightText: state.heightText,
        agreement: state.agreement,
      ),
    );
  }

  void changeHeight(String value) {
    if (state.isBusy) return;
    emit(
      ImtState(
        weightText: state.weightText,
        heightText: value,
        agreement: state.agreement,
      ),
    );
  }

  void changeAgreement(bool value) {
    if (state.isBusy) return;
    emit(
      ImtState(
        weightText: state.weightText,
        heightText: state.heightText,
        agreement: value,
      ),
    );
  }

  Future<void> calculate() async {
    if (state.isBusy) return;
    final weight = _parseNumber(state.weightText);
    final height = _parseNumber(state.heightText);

    String? weightError;
    String? heightError;
    String? agreementError;

    if (state.weightText.trim().isEmpty) {
      weightError = 'Пожалуйста, введите вес';
    } else if (weight == null) {
      weightError = 'Введите корректное число';
    } else if (weight < 5) {
      weightError = 'Вес не может быть меньше 5 кг';
    } else if (weight > 645) {
      weightError = 'Вес не может быть больше 645 кг';
    }

    if (state.heightText.trim().isEmpty) {
      heightError = 'Пожалуйста, введите рост';
    } else if (height == null) {
      heightError = 'Введите корректное число';
    } else if (height < 54.6) {
      heightError = 'Рост не может быть меньше 54,6 см';
    } else if (height > 272) {
      heightError = 'Рост не может быть больше 272 см';
    }

    if (!state.agreement) {
      agreementError = 'Необходимо согласие на обработку данных';
    }

    if (weightError != null || heightError != null || agreementError != null) {
      emit(
        ImtState(
          weightText: state.weightText,
          heightText: state.heightText,
          agreement: state.agreement,
          weightError: weightError,
          heightError: heightError,
          agreementError: agreementError,
        ),
      );
      return;
    }

    final heightM = height! / 100;
    final bmi = weight! / (heightM * heightM);

    String category;

    if (bmi <= 16) {
      category = 'Выраженный дефицит массы тела';
    } else if (bmi < 18.5) {
      category = 'Недостаточная масса тела';
    } else if (bmi < 25) {
      category = 'Норма';
    } else if (bmi < 30) {
      category = 'Избыточная масса тела (предожирение)';
    } else if (bmi < 35) {
      category = 'Ожирение первой степени';
    } else if (bmi < 40) {
      category = 'Ожирение второй степени';
    } else {
      category = 'Ожирение третьей степени (морбидное)';
    }

    final record = ImtRecord(
      weightText: state.weightText,
      heightText: state.heightText,
      agreement: state.agreement,
      bmi: bmi,
      category: category,
      createdAt: DateTime.now(),
    );

    emit(
      ImtState(
        weightText: record.weightText,
        heightText: record.heightText,
        agreement: record.agreement,
        isBusy: true,
      ),
    );

    await saveCalculation(record);
  }

  Future<void> reset() async {
    if (state.isBusy) return;

    final previous = state;

    emit(
      ImtState(
        weightText: previous.weightText,
        heightText: previous.heightText,
        agreement: previous.agreement,
        bmi: previous.bmi,
        category: previous.category,
        saved: previous.saved,
        isBusy: true,
      ),
    );

    try {
      await _storage.clearLast();

      if (!isClosed) {
        emit(const ImtState());
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          ImtState(
            weightText: previous.weightText,
            heightText: previous.heightText,
            agreement: previous.agreement,
            bmi: previous.bmi,
            category: previous.category,
            saved: previous.saved,
            storageMessage: 'Не удалось сбросить расчёт',
          ),
        );
      }
    }
  }

  Future<void> saveCalculation(ImtRecord record) async {
    bool saved = false;
    String? message;

    try {
      await _storage.saveHistory(record);
      saved = true;

      try {
        await _storage.saveLast(record);
      } catch (_) {
        message = 'История сохранена, но последний расчёт не сохранён';
      }
    } catch (_) {
      message = 'Не удалось сохранить расчёт';
    }

    if (isClosed) return;

    emit(
      ImtState(
        weightText: record.weightText,
        heightText: record.heightText,
        agreement: record.agreement,
        bmi: record.bmi,
        category: record.category,
        saved: saved,
        storageMessage: message,
      ),
    );
  }
}
