import 'package:flutter/material.dart';

import '../../../core/floor/floor_cell.dart';
import '../domain/routine_timeline.dart';
import 'timeline_colours.dart';

/// The floor area as a 3 x 3 grid, front (judges) at the bottom, with the
/// 5 zones shaded as in the CoP picture (#9.2.1.A).
///
/// Optionally shows [entries] in their cells with the path between them
/// (from [start] and to [finish], when set),
/// highlights a cell, reacts to taps, and accepts dragged [T] data (e.g. a
/// "Next DB" button dropped on a cell).
class FloorMat<T extends Object> extends StatelessWidget {
  const FloorMat({
    super.key,
    this.entries = const [],
    this.start,
    this.finish,
    this.highlighted,
    this.onTap,
    this.onDrop,
    this.showJudges = true,
  });

  /// Located items to show, in time order; the path joins them.
  final List<TimelineEntry> entries;

  /// Where the routine starts and finishes, or `null` when not set.
  final FloorCell? start;
  final FloorCell? finish;

  final FloorCell? highlighted;
  final ValueChanged<FloorCell>? onTap;

  /// Called when [T] data is dropped on a cell.
  final void Function(T data, FloorCell cell)? onDrop;

  /// Whether to label the front with "Judges".
  final bool showJudges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final located = [
      for (final entry in entries)
        if (entry.cell != null) entry,
    ];
    final path = [?start, for (final entry in located) entry.cell!, ?finish];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: colors.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    for (var row = 0; row < 3; row++)
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var column = 0; column < 3; column++)
                              Expanded(
                                child: _cell(
                                  context,
                                  FloorCell.at(row, column),
                                  located,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (path.length > 1)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _PathPainter(
                        cells: path,
                        color: colors.primary.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showJudges)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Front · Judges',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    FloorCell cell,
    List<TimelineEntry> located,
  ) {
    final colors = Theme.of(context).colorScheme;
    final here = [
      for (final entry in located)
        if (entry.cell == cell) entry,
    ];

    Widget content(bool hovering) => Container(
      key: ValueKey('floor-cell-${cell.number}'),
      decoration: BoxDecoration(
        color: hovering || cell == highlighted
            ? colors.primaryContainer
            : cell.isZone
            ? colors.surfaceContainerHighest
            : colors.surface,
        border: Border.all(color: colors.outlineVariant, width: 0.5),
      ),
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          Text(
            '${cell.number}',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          if (here.isNotEmpty || cell == start || cell == finish)
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 2,
                runSpacing: 2,
                children: [
                  if (cell == start) const _PlaceLabel('Start'),
                  for (final entry in here.take(here.length > 4 ? 3 : 4))
                    _ItemLabel(entry: entry),
                  if (here.length > 4)
                    Text(
                      '+${here.length - 3}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  if (cell == finish) const _PlaceLabel('Finish'),
                ],
              ),
            ),
        ],
      ),
    );

    final onDrop = this.onDrop;
    final onTap = this.onTap;
    Widget child = onDrop == null
        ? content(false)
        : DragTarget<T>(
            onAcceptWithDetails: (details) => onDrop(details.data, cell),
            builder: (context, candidates, _) => content(candidates.isNotEmpty),
          );
    if (onTap != null) {
      child = Semantics(
        button: true,
        label: '${cell.label} (cell ${cell.number})',
        child: InkWell(onTap: () => onTap(cell), child: child),
      );
    }
    return child;
  }
}

/// "Start" or "Finish", in neutral colours: neither is an item.
class _PlaceLabel extends StatelessWidget {
  const _PlaceLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onInverseSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// e.g. "DA1", in the item's colours.
class _ItemLabel extends StatelessWidget {
  const _ItemLabel({required this.entry});

  final TimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = ItemColours.of(entry.kind, theme.colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: colours.container,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${entry.kind.label}${entry.index + 1}',
        style: theme.textTheme.labelSmall?.copyWith(
          color: colours.onContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Straight lines between the middles of consecutive cells.
class _PathPainter extends CustomPainter {
  _PathPainter({required this.cells, required this.color});

  final List<FloorCell> cells;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    Offset middle(FloorCell cell) => Offset(
      (cell.column + 0.5) * size.width / 3,
      (cell.row + 0.5) * size.height / 3,
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(middle(cells.first).dx, middle(cells.first).dy);
    for (final cell in cells.skip(1)) {
      path.lineTo(middle(cell).dx, middle(cell).dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.color != color ||
      old.cells.length != cells.length ||
      !_sameCells(old.cells, cells);

  static bool _sameCells(List<FloorCell> a, List<FloorCell> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
