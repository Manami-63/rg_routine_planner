import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rg_routine_planner/features/music/domain/routine_music.dart';
import 'package:rg_routine_planner/features/routine_editor/presentation/routine_screen.dart';
import 'package:rg_routine_planner/features/routines/domain/routine.dart';
import 'package:rg_routine_planner/features/routines/domain/routine_file.dart';
import 'package:rg_routine_planner/features/routines/presentation/routine_actions.dart';
import 'package:rg_routine_planner/features/routines/presentation/routine_controller.dart';

import '../../db_calculator/pump_db_calculator.dart';
import '../../music/fake_music.dart';

/// A backup can be opened from another app while a routine page is open.
void main() {
  final day = DateTime.utc(2026, 11, 9);

  Routine onPhone() => emptyTestRoutine()
      .rename('Old name')
      .withNotes('Old notes')
      .withUpdatedAt(day);

  Future<void> restore(
    WidgetTester tester,
    Routine backedUp, {
    SharedMusic? music,
  }) async {
    final context = tester.element(find.byType(RoutineScreen));
    await importRoutineFile(
      context as WidgetRef,
      () async => Stream.fromIterable([
        RoutineFile.backupHeader(count: 1, now: day),
        RoutineFile.backupLine(backedUp, music: music),
      ]),
      messenger: ScaffoldMessenger.of(context),
      router: null,
    );
    await tester.pumpAndSettle();
  }

  RoutineController controller(WidgetTester tester) =>
      containerOf(tester)
          .read(routineControllerProvider(testRoutineId).notifier);

  Routine backup() => onPhone()
      .rename('Restored name')
      .withNotes('Restored notes')
      .withUpdatedAt(day.add(const Duration(days: 1)));

  testWidgets('the open page shows the restored routine and keeps it', (
    tester,
  ) async {
    final repository = await pumpDbCalculator(
      tester,
      routine: onPhone(),
      initialTab: RoutineTab.notes,
    );

    await restore(tester, backup());

    expect(find.widgetWithText(AppBar, 'Restored name'), findsOneWidget);
    expect(find.text('Restored notes'), findsOneWidget);

    // The next edit builds on the restored routine.
    controller(tester).setDanceStepCount(1);
    await tester.pumpAndSettle();
    final saved = repository.routines[testRoutineId]!;
    expect(saved.name, 'Restored name');
    expect(saved.notes, 'Restored notes');
    expect(saved.danceStepTimes, hasLength(1));
  });

  testWidgets('typing not saved yet counts as newer than the backup', (
    tester,
  ) async {
    final repository = await pumpDbCalculator(
      tester,
      routine: onPhone(),
      initialTab: RoutineTab.notes,
    );
    await tester.enterText(
      find.byKey(const ValueKey('routine-notes')),
      'Just typed',
    );

    await restore(tester, backup());

    expect(repository.routines[testRoutineId]!.notes, 'Just typed');
    expect(find.text('Just typed'), findsOneWidget);
  });

  testWidgets('the open page uses the restored music', (tester) async {
    final music = FakeMusic();
    music.library.files['a.mp3'] = 'old tune';
    final repository = await pumpDbCalculator(
      tester,
      routine: onPhone()
          .withMusic(const RoutineMusic(fileName: 'a.mp3', title: 'Old'))
          .withUpdatedAt(day),
      music: music,
    );

    await restore(
      tester,
      backup(),
      music: SharedMusic(
        title: 'New',
        extension: 'mp3',
        bytes: utf8.encode('new tune'),
      ),
    );
    controller(tester).setDanceStepCount(1);
    await tester.pumpAndSettle();

    final saved = repository.routines[testRoutineId]!.music!;
    expect(saved.title, 'New');
    expect(music.library.files[saved.fileName], 'new tune');
  });
}
