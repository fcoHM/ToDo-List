import 'package:flutter/material.dart';
import 'package:todo_list/core/constants.dart';
import 'package:todo_list/core/models/task.dart';
import 'package:todo_list/core/services/task_service.dart';
import 'package:todo_list/View/screens/task_form_screen.dart';
import 'package:todo_list/View/widgets/app_snackbar.dart';
import 'package:todo_list/View/widgets/priority_badge.dart';

class TaskDetailScreen extends StatefulWidget {
  final int taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _service = TaskService();
  Task? _task;
  bool _loading = true;
  bool _toggling = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final task = await _service.getTask(widget.taskId);
      if (mounted) setState(() => _task = task);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleComplete() async {
    if (_task == null || _toggling) return;
    setState(() => _toggling = true);
    try {
      final updated = await _service.patchTask(
        _task!.id,
        {'is_complete': !_task!.isComplete},
      );
      setState(() => _task = updated);
      if (mounted) {
        showSuccessSnackbar(
          context,
          updated.isComplete ? 'Marcada como completa' : 'Marcada como pendiente',
        );
      }
    } catch (e) {
      if (mounted) showErrorSnackbar(context, 'No se pudo actualizar');
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar tarea',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          '¿Seguro que deseas eliminar "${_task?.title}"?',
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
        await _service.deleteTask(_task!.id);
        if (mounted) {
          showSuccessSnackbar(context, 'Tarea eliminada');
          Navigator.pop(context, 'deleted');
        }
      } catch (e) {
        if (mounted) showErrorSnackbar(context, 'No se pudo eliminar');
      }
    }
  }

  Future<void> _openEdit() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: _task)),
    );
    if (result != null) setState(() => _task = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white70, size: 20),
          onPressed: () => Navigator.pop(context, _task),
        ),
        title: const Text(
          'Detalle de Tarea',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          if (_task != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white70),
              onPressed: _openEdit,
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFEF5350)),
              onPressed: _deleteTask,
              tooltip: 'Eliminar',
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF7C3AED)))
            : _error != null
                ? _ErrorState(message: _error!, onRetry: _loadTask)
                : _task == null
                    ? const SizedBox()
                    : _DetailBody(
                        task: _task!,
                        toggling: _toggling,
                        onToggle: _toggleComplete,
                        onEdit: _openEdit,
                      ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final Task task;
  final bool toggling;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  const _DetailBody({
    required this.task,
    required this.toggling,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final priorityColor = kPriorityColors[task.priority] ?? Colors.grey;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(20),
              border: Border(
                left: BorderSide(color: priorityColor, width: 5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          color: task.isComplete
                              ? Colors.white38
                              : Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          decoration: task.isComplete
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: Colors.white38,
                        ),
                      ),
                    ),
                    PriorityBadge(priority: task.priority),
                  ],
                ),
                if (task.description != null && task.description!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    task.description!,
                    style: TextStyle(
                      color: task.isComplete
                          ? Colors.white24
                          : Colors.white60,
                      fontSize: 15,
                      height: 1.5,
                      decoration: task.isComplete
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: Colors.white24,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Info rows
          _InfoCard(children: [
            _InfoRow(
              icon: Icons.flag_rounded,
              iconColor: priorityColor,
              label: 'Prioridad',
              value: kPriorityLabels[task.priority] ?? '—',
              valueColor: priorityColor,
            ),
            const Divider(color: Color(0xFF2A2A3E), height: 1),
            _InfoRow(
              icon: task.isComplete
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              iconColor: task.isComplete
                  ? const Color(0xFF66BB6A)
                  : Colors.white38,
              label: 'Estado',
              value: task.isComplete ? 'Completa' : 'Pendiente',
              valueColor: task.isComplete
                  ? const Color(0xFF66BB6A)
                  : Colors.white54,
            ),
            if (task.fechaCreacion != null) ...[
              const Divider(color: Color(0xFF2A2A3E), height: 1),
              _InfoRow(
                icon: Icons.calendar_today_rounded,
                iconColor: Colors.white38,
                label: 'Creada',
                value: _formatDate(task.fechaCreacion!),
              ),
            ],
            const Divider(color: Color(0xFF2A2A3E), height: 1),
            _InfoRow(
              icon: Icons.tag_rounded,
              iconColor: Colors.white38,
              label: 'ID',
              value: '#${task.id}',
            ),
          ]),

          const SizedBox(height: 24),

          // Toggle complete button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: toggling ? null : onToggle,
              style: ElevatedButton.styleFrom(
                backgroundColor: task.isComplete
                    ? const Color(0xFF2A2A3E)
                    : const Color(0xFF66BB6A).withOpacity(0.15),
                disabledBackgroundColor: Colors.white12,
                side: BorderSide(
                  color: task.isComplete
                      ? Colors.white24
                      : const Color(0xFF66BB6A),
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              icon: toggling
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white54))
                  : Icon(
                      task.isComplete
                          ? Icons.undo_rounded
                          : Icons.check_circle_outline_rounded,
                      color: task.isComplete
                          ? Colors.white38
                          : const Color(0xFF66BB6A),
                    ),
              label: Text(
                task.isComplete
                    ? 'Marcar como pendiente'
                    : 'Marcar como completa',
                style: TextStyle(
                  color: task.isComplete
                      ? Colors.white38
                      : const Color(0xFF66BB6A),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Edit button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED).withOpacity(0.15),
                side: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF7C3AED)),
              label: const Text(
                'Editar tarea',
                style: TextStyle(
                  color: Color(0xFF7C3AED),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'ene', 'feb', 'mar', 'abr', 'may', 'jun',
        'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 56, color: Colors.white24),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white38)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED)),
              child: const Text('Reintentar',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
