import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/date_util.dart';
import '../../data/models.dart';

/// The hour grid of one day. Each task due that day is a chip in the hour of
/// its deadline; dragging it to another hour asks the owner to move it. The
/// grid scrolls on its own so it never pushes the task list off screen.
class DayTimeline extends StatelessWidget {
  const DayTimeline({
    super.key,
    required this.date,
    required this.tasks,
    required this.onMove,
  });

  final DateTime date;
  final List<Task> tasks;

  /// Called with the task and the hour it was dropped on.
  final void Function(Task task, int hour) onMove;

  static const int startHour = 6;
  static const int endHour = 23;
  static const double rowHeight = 44;

  int _hourOf(Task task) {
    final deadline = task.deadline;
    if (deadline == null) return -1;
    return DateTime.fromMillisecondsSinceEpoch(deadline).hour;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    // The "current hour" mark only makes sense on today's grid.
    final currentHour = DateUtil.isSameDay(date, now) ? now.hour : -1;
    return SizedBox(
      height: 180,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: endHour - startHour + 1,
        itemBuilder: (context, index) {
          final hour = startHour + index;
          final inHour = tasks.where((task) => _hourOf(task) == hour).toList();
          return DragTarget<String>(
            onAcceptWithDetails: (details) {
              final task =
                  tasks.where((task) => task.id == details.data).firstOrNull;
              if (task == null) return;
              HapticFeedback.selectionClick();
              onMove(task, hour);
            },
            builder: (context, candidate, rejected) {
              final highlighted = candidate.isNotEmpty;
              return Container(
                height: rowHeight,
                decoration: BoxDecoration(
                  color: highlighted
                      ? colors.primaryContainer.withValues(alpha: 0.5)
                      : null,
                  border: Border(
                    top: BorderSide(color: colors.outlineVariant, width: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        '${hour.toString().padLeft(2, '0')}:00',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: hour == currentHour
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: hour == currentHour
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final task in inHour)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                // Long press, not a plain drag: inside a
                                // scrolling grid the vertical drag belongs
                                // to the scroll until the press is held.
                                child: LongPressDraggable<String>(
                                  data: task.id,
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: _chip(context, task, dragging: true),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.3,
                                    child: _chip(context, task),
                                  ),
                                  child: _chip(context, task),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _chip(BuildContext context, Task task, {bool dragging = false}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      constraints: const BoxConstraints(maxWidth: 160),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
        boxShadow: dragging
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Text(
        task.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colors.onSecondaryContainer,
        ),
      ),
    );
  }
}
