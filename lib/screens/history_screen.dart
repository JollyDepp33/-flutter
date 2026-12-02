import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'history_cubit.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit()..loadHistory(),
      child: const HistoryView(),
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История расчётов'),
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state is HistoryLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is HistoryError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is HistoryLoaded) {
            if (state.records.isEmpty) {
              return const Center(
                child: Text('История пока пуста'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.records.length,
              itemBuilder: (context, index) {
                final record = state.records[index];

                Color resultColor = Colors.green;

                if (record.bmi <= 16 || record.bmi >= 30) {
                  resultColor = Colors.red;
                } else if (
                  record.bmi < 18.5 || record.bmi >= 25
                ) {
                  resultColor = Colors.orange;
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Расчёт № ${record.id}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          record.createdAt
                              .toString()
                              .substring(0, 19),
                        ),

                        const Divider(),

                        Text('Вес: ${record.weightText} кг'),
                        Text('Рост: ${record.heightText} см'),
                        Text(
                          'Согласие: ${record.agreement ? "Да" : "Нет"}',
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'ИМТ: ${record.bmi.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: resultColor,
                          ),
                        ),

                        Text(
                          record.category,
                          style: TextStyle(
                            color: resultColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}