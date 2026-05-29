import 'package:flutter/material.dart';
import 'package:todo_list/core/constants.dart';
import 'package:todo_list/core/models/task.dart';
import 'package:todo_list/core/services/task_service.dart';
import 'package:todo_list/View/widgets/priority_badge.dart';
import 'package:todo_list/View/widgets/app_snackbar.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onDeleted;
  final ValueChanged<Task> onUpdated;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onDeleted,
    required this.onUpdated,
    required this.onTap,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard>
    with SingleTickerProviderStateMixin {
  final _service = TaskService();
  bool _toggling = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _toggleComplete() async {
    if (_toggling) return;
    setState(() => _toggling = true);
    try {
      final updated = await _service.patchTask(
        widget.task.id,
        {'is_complete': !widget.task.isComplete},
      );
      widget.onUpdated(updated);
    } catch (e) {
      if (mounted) showErrorSnackbar(context, 'No se pudo actualizar');
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar tarea',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          '¿Seguro que deseas eliminar "${widget.task.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF5350),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await _service.deleteTask(widget.task.id);
        widget.onDeleted();
        if (mounted) {
          showSuccessSnackbar(context, 'Tarea eliminada');
        }
      } catch (e) {
        if (mounted) showErrorSnackbar(context, 'No se pudo eliminar');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final priorityColor = kPriorityColors[task.priority] ?? Colors.grey;
    final isComplete = task.isComplete;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  left: BorderSide(color: priorityColor, width: 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Complete toggle
                    GestureDetector(
                      onTap: _toggleComplete,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isComplete
                              ? const Color(0xFF66BB6A)
                              : Colors.transparent,
                          border: Border.all(
                            color: isComplete
                                ? const Color(0xFF66BB6A)
                                : Colors.white38,
                            width: 2,
                          ),
                        ),
                        child: _toggling
                            ? const Center(
                                child: SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : isComplete
                                ? const Icon(Icons.check_rounded,
                                    size: 14, color: Colors.white)
                                : null,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title + priority
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  task.title,
                                  style: TextStyle(
                                    color: isComplete
                                        ? Colors.white30
                                        : Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    decoration: isComplete
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: Colors.white30,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              PriorityBadge(
                                  priority: task.priority, compact: true),
                            ],
                          ),

                          // Description
                          if (task.description != null &&
                              task.description!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              task.description!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isComplete
                                    ? Colors.white.withValues(alpha: 0.18)
                                    : Colors.white54,
                                fontSize: 13,
                                decoration: isComplete
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                          ],

                          // Footer: date + delete
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (task.fechaCreacion != null) ...[
                                Icon(Icons.calendar_today_rounded,
                                    size: 11,
                                    color: Colors.white.withOpacity(0.3)),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDate(task.fechaCreacion!),
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.3),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              GestureDetector(
                                onTap: _confirmDelete,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16,
                                    color: Colors.red.withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}
