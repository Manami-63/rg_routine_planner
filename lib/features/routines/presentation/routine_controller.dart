import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/scoring/apparatus.dart';
import '../../da_calculator/domain/da_routine.dart';
import '../../db_calculator/domain/db_routine.dart';
import '../../levels/domain/competition_level.dart';
import '../../music/domain/routine_music.dart';
import '../domain/routine.dart';
import 'routine_details_form.dart';
import 'routine_providers.dart';

/// Thrown when the requested routine does not exist (e.g. it was deleted).
class RoutineNotFoundException implements Exception {
  const RoutineNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'Routine $id not found';
}

enum SaveStatus { saved, saving, failed }

/// One controller per routine id ("family"), loaded from the repository.
///
/// `autoDispose`: when the calculator screen closes, the controller is
/// disposed and any pending save is written immediately.
final routineControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RoutineController, Routine, String>(
      RoutineController.new,
      // A missing routine will not appear by retrying; real errors get a
      // manual Retry button instead of a long automatic back-off.
      retry: (_, _) => null,
    );

/// The loaded routine. Only watch this once [routineControllerProvider] has
/// data (the calculator screen handles loading and errors first).
final routineProvider = Provider.autoDispose.family<Routine, String>(
  (ref, id) => ref.watch(routineControllerProvider(id)).requireValue,
);

/// The level's requirements for this routine's apparatus, or `null` when
/// no level is chosen or its requirements are not in the app.
final routineRequirementsProvider = Provider.autoDispose
    .family<LevelRequirements?, String>(
      (ref, id) => ref.watch(
        routineProvider(id)
            .select((r) => r.level?.requirementsFor(r.apparatus)),
      ),
    );

/// Shown in the app bar so users can trust automatic saving.
final routineSaveStatusProvider = NotifierProvider.autoDispose
    .family<SaveStatusNotifier, SaveStatus, String>(SaveStatusNotifier.new);

class SaveStatusNotifier extends Notifier<SaveStatus> {
  SaveStatusNotifier(this.routineId);

  final String routineId;

  @override
  SaveStatus build() => SaveStatus.saved;

  void set(SaveStatus status) => state = status;
}

class RoutineController extends AsyncNotifier<Routine> {
  RoutineController(this.routineId);

  final String routineId;

  /// Typing pauses this long before the name or notes are saved.
  static const nameSaveDelay = Duration(milliseconds: 500);

  Timer? _debounce;

  /// The routine waiting for a debounced save, if any. Kept in a field
  /// because `state` must not be read while the notifier is disposing.
  Routine? _pending;

  /// Saves run one after another, so an older save can never overwrite a
  /// newer one.
  Future<void> _saveChain = Future.value();

  @override
  Future<Routine> build() async {
    final repository = ref.watch(routineRepositoryProvider);
    ref.onDispose(() {
      // Flush a pending (debounced) save when leaving the screen.
      _debounce?.cancel();
      final pending = _pending;
      if (pending != null) {
        _saveChain = _saveChain.then((_) => repository.saveRoutine(pending));
      }
    });

    final routine = await repository.fetchRoutine(routineId);
    if (routine == null) throw RoutineNotFoundException(routineId);
    return routine;
  }

  void rename(String name) =>
      _update((routine) => routine.rename(name), debounce: true);

  void updateNotes(String notes) =>
      _update((routine) => routine.withNotes(notes), debounce: true);

  void setDanceStepCount(int count) =>
      _update((routine) => routine.withDanceStepCount(count));

  void setMusic(RoutineMusic? music) =>
      _update((routine) => routine.withMusic(music));

  void selectApparatus(Apparatus? apparatus) =>
      _update((routine) => routine.withApparatus(apparatus));

  void selectLevel(CompetitionLevel? level) =>
      _update((routine) => routine.withLevel(level));

  /// Applies the name, apparatus and level from the details form at once.
  void updateDetails(RoutineDetails details) => _update(details.applyTo);

  /// Applies a change to the DB content. DB-specific helpers live in the
  /// DB calculator feature (see `DbRoutineEditing`).
  void updateDb(DbRoutine Function(DbRoutine db) change) =>
      _update((routine) => routine.withDb(change(routine.db)));

  /// Applies a change to the DA content. DA-specific helpers live in the
  /// DA calculator feature (see `DaRoutineEditing`).
  void updateDa(DaRoutine Function(DaRoutine da) change) =>
      _update((routine) => routine.withDa(change(routine.da)));

  /// Applies a change spanning DB, DA and S, e.g. music times (see
  /// `RoutineTimelineEditing`).
  void updateRoutine(Routine Function(Routine routine) change) =>
      _update(change);

  /// Applies [change] and returns a function that undoes it, for an Undo
  /// button. The undo puts the whole routine back as it was, so it does
  /// nothing once anything else has changed the routine (another edit, a
  /// restored backup): that later change is never lost.
  void Function() updateUndoable(Routine Function(Routine routine) change) {
    final before = state.requireValue;
    _update(change);
    final after = state.requireValue;
    return () {
      if (!ref.mounted || !identical(state.value, after)) return;
      _update((_) => before);
    };
  }

  /// Saves now, e.g. to retry after a failure.
  void saveNow() => _save();

  /// Saves any typing still waiting for a pause, and completes when every
  /// save so far is done.
  Future<void> flush() {
    if (_pending != null) _save();
    return _saveChain;
  }

  /// Shows the stored routine after it was replaced outside this controller
  /// (a restored backup), so the next edit builds on that version. Sets the
  /// state rather than rebuilding, because open widgets hold this notifier.
  Future<void> reload() async {
    try {
      await future;
    } on Object {
      // It could not be opened before; it may be there now.
      if (ref.mounted) ref.invalidateSelf();
      return;
    }
    if (!ref.mounted) return;
    final stored = await ref
        .read(routineRepositoryProvider)
        .fetchRoutine(routineId);
    if (stored == null || !ref.mounted) return;
    _debounce?.cancel();
    _pending = null;
    state = AsyncData(stored);
  }

  void _update(Routine Function(Routine) change, {bool debounce = false}) {
    final updated = change(state.requireValue)
        .withUpdatedAt(DateTime.now().toUtc());
    state = AsyncData(updated);

    _debounce?.cancel();
    if (debounce) {
      _pending = updated;
      _setStatus(SaveStatus.saving);
      _debounce = Timer(nameSaveDelay, _save);
    } else {
      _save();
    }
  }

  void _save() {
    _debounce?.cancel();
    _pending = null;
    final routine = state.requireValue;
    final repository = ref.read(routineRepositoryProvider);
    _setStatus(SaveStatus.saving);
    _saveChain = _saveChain
        .then((_) => repository.saveRoutine(routine))
        .then(
          (_) => _setStatus(SaveStatus.saved),
          onError: (Object _) => _setStatus(SaveStatus.failed),
        );
  }

  void _setStatus(SaveStatus status) {
    // A save can finish after the screen (and this controller) is gone.
    if (!ref.mounted) return;
    ref.read(routineSaveStatusProvider(routineId).notifier).set(status);
  }
}
