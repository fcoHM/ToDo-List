import 'package:flutter/material.dart';
import 'package:todo_list/core/constants.dart';
import 'package:todo_list/core/models/task.dart';
import 'package:todo_list/core/services/task_service.dart';
import 'package:todo_list/View/widgets/app_snackbar.dart';
import 'package:todo_list/View/widgets/priority_badge.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = create mode, non-null = edit mode

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _service = TaskService();

  int _priority = 2;
  bool _submitting = false;
  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _titleController.text = widget.task!.title;
      _descController.text = widget.task!.description ?? '';
      _priority = widget.task!.priority;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      Task result;
      if (_isEdit) {
        result = await _service.updateTask(
          widget.task!.copyWith(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            priority: _priority,
          ),
        );
      } else {
        result = await _service.createTask(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          priority: _priority,
        );
      }
      if (mounted) {
        showSuccessSnackbar(
          context,
          _isEdit ? 'Tarea actualizada' : 'Tarea creada exitosamente',
        );
        Navigator.pop(context, result);
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackbar(context, 'Error: ${e.toString()}');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Editar Tarea' : 'Nueva Tarea',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title field
                _FieldLabel('Título *'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDecoration('Ej. Revisar documentos'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'El título es requerido' : null,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),

                // Description field
                _FieldLabel('Descripción'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descController,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDecoration('Detalles opcionales…'),
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 24),

                // Priority selector
                _FieldLabel('Prioridad'),
                const SizedBox(height: 12),
                Row(
                  children: kPriorityLabels.entries.map((e) {
                    final color = kPriorityColors[e.key]!;
                    final isSelected = _priority == e.key;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: e.key < 3 ? 10 : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _priority = e.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color.withOpacity(0.15)
                                  : const Color(0xFF1E1E2E),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? color : const Color(0xFF3A3A50),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.flag_rounded,
                                  color: isSelected ? color : Colors.white30,
                                  size: 22,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  e.value,
                                  style: TextStyle(
                                    color: isSelected ? color : Colors.white38,
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 36),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      disabledBackgroundColor:
                          const Color(0xFF7C3AED).withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEdit ? 'Guardar cambios' : 'Crear tarea',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
      filled: true,
      fillColor: const Color(0xFF1E1E2E),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFF3A3A50), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFFEF5350), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide:
            const BorderSide(color: Color(0xFFEF5350), width: 1.5),
      ),
      errorStyle:
          const TextStyle(color: Color(0xFFEF5350), fontSize: 12),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}
