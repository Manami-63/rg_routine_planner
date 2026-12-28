import '../../../core/floor/floor_cell.dart';
import '../../../core/scoring/db_element_group.dart';
import '../../routines/domain/routine.dart';
import 'routine_timeline.dart';

// Use of the space (CoP Artistry #9), from the marked items' floor cells.
// Advisory only: cells are a rough 3 x 3 grid, and the gymnast's travelling
// between items is only guessed.

/// A known place on the gymnast's way: the routine's start, a marked item
/// (e.g. "DB 2") or the finish.
typedef FloorStop = ({String label, FloorCell cell});

/// How the 5 zones (#9.2) are reached.
class FloorZoneReport {
  const FloorZoneReport({required this.visitedBy, required this.passedBy});

  /// Each zone with a stop in it, and the first such stop.
  final Map<FloorCell, FloorStop> visitedBy;

  /// Zones with no stop that a straight move between two consecutive stops
  /// crosses, and the first such pair.
  final Map<FloorCell, (FloorStop, FloorStop)> passedBy;

  /// Zones neither visited nor passed through.
  List<FloorCell> get missing => [
    for (final zone in FloorCell.zones)
      if (!visitedBy.containsKey(zone) && !passedBy.containsKey(zone)) zone,
  ];
}

/// The zone report for the routine's start, marked items and finish, or
/// `null` when no item has a cell yet (too early to check).
FloorZoneReport? floorZoneReport(Routine routine) {
  final items = <FloorStop>[
    for (final entry in routine.timelineEntries)
      if (entry.cell case final cell?)
        (label: '${entry.kind.label} ${entry.index + 1}', cell: cell),
  ];
  if (items.isEmpty) return null;
  final stops = <FloorStop>[
    if (routine.startCell case final cell?) (label: 'the start', cell: cell),
    ...items,
    if (routine.finishCell case final cell?) (label: 'the finish', cell: cell),
  ];

  final visitedBy = <FloorCell, FloorStop>{};
  for (final stop in stops) {
    if (stop.cell.isZone) visitedBy.putIfAbsent(stop.cell, () => stop);
  }
  final passedBy = <FloorCell, (FloorStop, FloorStop)>{};
  for (var i = 1; i < stops.length; i++) {
    final (from, to) = (stops[i - 1], stops[i]);
    for (final cell in from.cell.crossedTo(to.cell)) {
      if (cell.isZone && !visitedBy.containsKey(cell)) {
        passedBy.putIfAbsent(cell, () => (from, to));
      }
    }
  }
  return FloorZoneReport(visitedBy: visitedBy, passedBy: passedBy);
}

/// Runs of 3 or more Difficulties in a row in the same cell (#9.4.1: the
/// same placement maintained for 3 or more Difficulties), each as the items
/// in it, in time order.
///
/// Difficulties are DB and DA. Risks and jumps/leaps involve travelling, so
/// they are not counted (and do not break a run). A DB and a DA performed
/// together (`RoutineTimeline.partnerOf`: the same time) count as one. An
/// item without a cell breaks a run.
List<List<TimelineEntry>> samePlacementRuns(Routine routine) {
  bool counts(TimelineEntry entry) => switch (entry.kind) {
    TimelineKind.da => true,
    TimelineKind.db =>
      routine.db.elements[entry.index].group != DbElementGroup.jump,
    TimelineKind.risk || TimelineKind.danceStep => false,
  };

  // Group a DB and a DA performed in the same moment.
  final difficulties = <List<TimelineEntry>>[];
  for (final entry in routine.timelineEntries.where(counts)) {
    final last = difficulties.lastOrNull;
    if (last != null &&
        last.length == 1 &&
        routine.partnerOf(entry.kind, entry.index) == last.single.index &&
        last.single.kind == entry.kind.partnerKind) {
      last.add(entry);
    } else {
      difficulties.add([entry]);
    }
  }

  final runs = <List<TimelineEntry>>[];
  var run = <List<TimelineEntry>>[];
  void endRun() {
    if (run.length >= 3) runs.add([for (final d in run) ...d]);
    run = [];
  }

  for (final difficulty in difficulties) {
    final cell = difficulty.first.cell;
    if (cell == null) {
      endRun();
      continue;
    }
    if (run.isNotEmpty && run.first.first.cell != cell) endRun();
    run.add(difficulty);
  }
  endRun();
  return runs;
}
