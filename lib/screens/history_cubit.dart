import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/imt_record.dart';
import '../data/imt_storage.dart';

abstract class HistoryState {
  const HistoryState();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<ImtRecord> records;

  const HistoryLoaded(this.records);
}

class HistoryError extends HistoryState {
  final String message;

  const HistoryError(this.message);
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(const HistoryLoading());

  final ImtStorage _storage = ImtStorage();

  Future<void> loadHistory() async {
    if (isClosed) return;

    emit(const HistoryLoading());

    try {
      final records = await _storage.loadHistory();

      if (!isClosed) {
        emit(HistoryLoaded(records));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const HistoryError(
            'Не удалось загрузить историю',
          ),
        );
      }
    }
  }
}