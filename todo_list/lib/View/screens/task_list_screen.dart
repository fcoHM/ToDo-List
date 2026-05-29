import 'package:flutter/material.dart';
import 'package:todo_list/core/models/task.dart';
import 'package:todo_list/core/services/task_service.dart';
import 'package:todo_list/View/screens/task_detail_screen.dart';
import 'package:todo_list/View/screens/task_form_screen.dart';
import 'package:todo_list/View/widgets/app_snackbar.dart';
import 'package:todo_list/View/widgets/filter_bar.dart';
import 'package:todo_list/View/widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  final _service = TaskService();

  List<Task> _allTasks = [];
  List<Task> _filtered = [];
  bool _loading = true;
  String? _error;

  // Filter state
  String _searchQuery = '';
  StatusFilter _statusFilter = StatusFilter.all;
  int? _priorityFilter;
  SortOption _sort = SortOption.priority;

  late final AnimationController _fabAnim;

  @override
  void initState() {
    super.initState();
    _fabAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadTasks();
  }

  @override
  void dispose() {
    _fabAnim.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tasks = await _service.getTasks();
      if (mounted) {
        setState(() {
          _allTasks = tasks;
          _applyFilters();
        });
        _fabAnim.forward();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    List<Task> result = List.from(_allTasks);

    // Search
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Status
    switch (_statusFilter) {
      case StatusFilter.complete:
        result = result.where((t) => t.isComplete).toList();
        break;
      case StatusFilter.incomplete:
        result = result.where((t) => !t.isComplete).toList();
        break;
      case StatusFilter.all:
        break;
    }

    // Priority
    if (_priorityFilter != null) {
      result = result.where((t) => t.priority == _priorityFilter).toList();
    }

    // Sort
    switch (_sort) {
      case SortOption.priority:
        result.sort((a, b) => a.priority.compareTo(b.priority));
        break;
      case SortOption.dateNewest:
        result.sort((a, b) {
          final dateA = a.fechaCreacion ?? '';
          final dateB = b.fechaCreacion ?? '';
          return dateB.compareTo(dateA);
        });
        break;
      case SortOption.dateOldest:
        result.sort((a, b) {
          final dateA = a.fechaCreacion ?? '';
          final dateB = b.fechaCreacion ?? '';
          return dateA.compareTo(dateB);
        });
        break;
      case SortOption.title:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
    }

    _filtered = result;
  }

  void _updateTask(Task updated) {
    setState(() {
      final idx = _allTasks.indexWhere((t) => t.id == updated.id);
      if (idx != -1) _allTasks[idx] = updated;
      _applyFilters();
    });
  }

  void _removeTask(int id) {
    setState(() {
      _allTasks.removeWhere((t) => t.id == id);
      _applyFilters();
    });
  }

  Future<void> _openCreate() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const TaskFormScreen()),
    );
    if (result != null) {
      setState(() {
        _allTasks.insert(0, result);
        _applyFilters();
      });
      if (mounted) showSuccessSnackbar(context, 'Tarea creada');
    }
  }

  Future<void> _openDetail(Task task) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => TaskDetailScreen(taskId: task.id)),
    );
    if (result is Task) {
      _updateTask(result);
    } else if (result == 'deleted') {
      _removeTask(task.id);
    }
  }

  // Computed stats
  int get _totalCount => _allTasks.length;
  int get _completedCount => _allTasks.where((t) => t.isComplete).length;
  double get _completionRate =>
      _totalCount == 0 ? 0 : _completedCount / _totalCount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (!_loading && _error == null) ...[
              _buildStatsBar(),
              FilterBar(
                onSearchChanged: (q) {
                  _searchQuery = q;
                  setState(_applyFilters);
                },
                onStatusChanged: (s) {
                  _statusFilter = s;
                  setState(_applyFilters);
                },
                onPriorityChanged: (p) {
                  _priorityFilter = p;
                  setState(_applyFilters);
                },
                onSortChanged: (s) {
                  _sort = s;
                  setState(_applyFilters);
                },
              ),
            ],
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: CurvedAnimation(parent: _fabAnim, curve: Curves.elasticOut),
        child: FloatingActionButton.extended(
          onPressed: _openCreate,
          backgroundColor: const Color(0xFF7C3AED),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva tarea',
              style: TextStyle(fontWeight: FontWeight.bold)),
          elevation: 4,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mis Tareas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _loading
                      ? 'Cargando…'
                      : '$_totalCount tarea${_totalCount != 1 ? 's' : ''}  ·  $_completedCount completa${_completedCount != 1 ? 's' : ''}',
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
            onPressed: _loadTasks,
            tooltip: 'Actualizar',
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    if (_totalCount == 0) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _completionRate,
              backgroundColor: const Color(0xFF2A2A3E),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF66BB6A)),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(_completionRate * 100).toStringAsFixed(0)}% completado',
            style:
                const TextStyle(color: Colors.white30, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF7C3AED)),
            SizedBox(height: 16),
            Text('Cargando tareas…',
                style: TextStyle(color: Colors.white38, fontSize: 14)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 64, color: Colors.white24),
              const SizedBox(height: 16),
              const Text(
                'No se pudo conectar al servidor',
                style: TextStyle(
                    color: Colors.white60,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white30, fontSize: 12),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadTasks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text('Reintentar',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _allTasks.isEmpty
                  ? Icons.check_circle_outline_rounded
                  : Icons.search_off_rounded,
              size: 64,
              color: Colors.white24,
            ),
            const SizedBox(height: 16),
            Text(
              _allTasks.isEmpty
                  ? '¡No hay tareas aún!'
                  : 'Sin resultados para esos filtros',
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _allTasks.isEmpty
                  ? 'Toca el botón + para crear tu primera tarea'
                  : 'Intenta con otros filtros o términos de búsqueda',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white30, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTasks,
      color: const Color(0xFF7C3AED),
      backgroundColor: const Color(0xFF1E1E2E),
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _filtered.length,
        itemBuilder: (ctx, i) {
          final task = _filtered[i];
          return TaskCard(
            key: ValueKey(task.id),
            task: task,
            onTap: () => _openDetail(task),
            onUpdated: _updateTask,
            onDeleted: () => _removeTask(task.id),
          );
        },
      ),
    );
  }
}
