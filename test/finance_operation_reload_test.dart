import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_financial_journal/finance_database.dart';
import 'package:lab8_financial_journal/finance_operation.dart';
import 'package:lab8_financial_journal/finance_repository.dart';
import 'package:lab8_financial_journal/finance_state.dart';

class _RepositoryMock extends FinanceRepository {
  _RepositoryMock() : super(FinanceDatabase.instance);

  final calls = <(String, Object?)>[];
  List<FinanceOperation> records = [];
  Future<void> Function() completeWrite = () async {};
  StateError? readError;

  @override
  Future<void> addOperation(FinanceOperation operation) {
    calls.add(('add', operation));
    return completeWrite();
  }

  @override
  Future<void> updateOperation(FinanceOperation operation) {
    calls.add(('update', operation));
    return completeWrite();
  }

  @override
  Future<void> deleteOperation(int id) {
    calls.add(('delete', id));
    return completeWrite();
  }

  @override
  Future<List<FinanceOperation>> getOperations() async {
    calls.add(('read', null));
    final error = readError;
    if (error != null) throw error;
    return records;
  }
}

void main() {
  final operation = FinanceOperation(
    id: 17,
    type: OperationType.expense,
    amount: 25,
    category: 'Еда',
    description: 'Обед',
    date: DateTime(2026, 1, 15),
  );

  late _RepositoryMock repository;
  late FinanceState state;

  setUp(() {
    repository = _RepositoryMock();
    state = FinanceState(repository);
  });

  tearDown(() => state.dispose());

  final scenarios = [
    (
      name: 'add',
      argument: operation,
      invoke: (FinanceState state) => state.addOperation(operation),
      recordsAfterWrite: [operation],
    ),
    (
      name: 'update',
      argument: operation,
      invoke: (FinanceState state) => state.updateOperation(operation),
      recordsAfterWrite: [operation],
    ),
    (
      name: 'delete',
      argument: operation.id!,
      invoke: (FinanceState state) => state.deleteOperation(operation.id!),
      recordsAfterWrite: <FinanceOperation>[],
    ),
  ];

  for (final scenario in scenarios) {
    test('${scenario.name} writes and reloads exactly once', () async {
      repository.records = [operation];
      await state.loadOperations();
      repository.calls.clear();
      repository.records = scenario.recordsAfterWrite;

      await scenario.invoke(state);

      expect(repository.calls, [
        (scenario.name, scenario.argument),
        ('read', null),
      ]);
      expect(state.operations, scenario.recordsAfterWrite);
    });

    test(
      '${scenario.name} propagates a write failure without reloading',
      () async {
        repository.records = [operation];
        await state.loadOperations();
        repository.calls.clear();
        final failure = StateError('write failed');
        repository.completeWrite = () async => throw failure;

        await expectLater(scenario.invoke(state), throwsA(same(failure)));

        expect(repository.calls, [(scenario.name, scenario.argument)]);
        expect(state.operations, [operation]);
      },
    );
  }

  test('reload waits for the pending write to finish', () async {
    final write = Completer<void>();
    repository.completeWrite = () => write.future;

    final pending = state.addOperation(operation);
    await Future<void>.delayed(Duration.zero);
    expect(repository.calls, [('add', operation)]);

    write.complete();
    await pending;

    expect(repository.calls, [('add', operation), ('read', null)]);
  });

  test(
    'failed reload preserves the existing list without retrying the write',
    () async {
      repository.records = [operation];
      await state.loadOperations();
      repository.calls.clear();
      final failure = StateError('read failed');
      repository.readError = failure;

      await state.deleteOperation(operation.id!);

      expect(repository.calls, [('delete', operation.id), ('read', null)]);
      expect(state.operations, [operation]);
      expect(state.error, failure.toString());
      expect(state.isLoading, isFalse);
    },
  );
}
