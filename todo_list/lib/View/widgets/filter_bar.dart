import 'package:flutter/material.dart';
import 'package:todo_list/core/constants.dart';

enum StatusFilter { all, complete, incomplete }

enum SortOption { priority, dateNewest, dateOldest, title }

class FilterBar extends StatefulWidget {
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<StatusFilter> onStatusChanged;
  final ValueChanged<int?> onPriorityChanged;
  final ValueChanged<SortOption> onSortChanged;

  const FilterBar({
    super.key,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onSortChanged,
  });

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  final _searchController = TextEditingController();
  StatusFilter _status = StatusFilter.all;
  int? _priority;
  SortOption _sort = SortOption.priority;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: widget.onSearchChanged,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Buscar tareas…',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
              prefixIcon:
                  Icon(Icons.search, color: Colors.white.withOpacity(0.5)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear,
                          color: Colors.white.withOpacity(0.5), size: 18),
                      onPressed: () {
                        _searchController.clear();
                        widget.onSearchChanged('');
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF1E1E2E),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                    color: Color(0xFF7C3AED), width: 1.5),
              ),
            ),
          ),
        ),

        // Chips row
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // Status filter chips
              _StatusChip(
                label: 'Todas',
                selected: _status == StatusFilter.all,
                onTap: () {
                  setState(() => _status = StatusFilter.all);
                  widget.onStatusChanged(StatusFilter.all);
                },
              ),
              const SizedBox(width: 8),
              _StatusChip(
                label: 'Pendientes',
                icon: Icons.radio_button_unchecked_rounded,
                selected: _status == StatusFilter.incomplete,
                onTap: () {
                  setState(() => _status = StatusFilter.incomplete);
                  widget.onStatusChanged(StatusFilter.incomplete);
                },
              ),
              const SizedBox(width: 8),
              _StatusChip(
                label: 'Completas',
                icon: Icons.check_circle_outline_rounded,
                selected: _status == StatusFilter.complete,
                color: const Color(0xFF66BB6A),
                onTap: () {
                  setState(() => _status = StatusFilter.complete);
                  widget.onStatusChanged(StatusFilter.complete);
                },
              ),
              const SizedBox(width: 16),
              const VerticalDivider(
                  color: Color(0xFF3A3A50), width: 1, indent: 8, endIndent: 8),
              const SizedBox(width: 16),

              // Priority filter chips
              _PriorityChip(
                label: 'Prioridad',
                selected: _priority == null,
                color: Colors.white,
                onTap: () {
                  setState(() => _priority = null);
                  widget.onPriorityChanged(null);
                },
              ),
              ...kPriorityLabels.entries.map((e) {
                final color = kPriorityColors[e.key]!;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _PriorityChip(
                    label: e.value,
                    selected: _priority == e.key,
                    color: color,
                    onTap: () {
                      setState(() => _priority = e.key);
                      widget.onPriorityChanged(e.key);
                    },
                  ),
                );
              }),
              const SizedBox(width: 16),
              const VerticalDivider(
                  color: Color(0xFF3A3A50), width: 1, indent: 8, endIndent: 8),
              const SizedBox(width: 16),

              // Sort menu
              _SortButton(
                current: _sort,
                onChanged: (v) {
                  setState(() => _sort = v);
                  widget.onSortChanged(v);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── Internal chip widgets ────────────────────────────────────────────────────

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    this.icon,
    required this.selected,
    this.color = const Color(0xFF7C3AED),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.18) : const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : const Color(0xFF3A3A50),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: selected ? color : Colors.white54),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.white54,
                fontSize: 12,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.18) : const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : const Color(0xFF3A3A50),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white54,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final SortOption current;
  final ValueChanged<SortOption> onChanged;

  const _SortButton({required this.current, required this.onChanged});

  String get _label {
    switch (current) {
      case SortOption.priority:
        return 'Prioridad ↑';
      case SortOption.dateNewest:
        return 'Más reciente';
      case SortOption.dateOldest:
        return 'Más antigua';
      case SortOption.title:
        return 'Título A-Z';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<SortOption>(
      onSelected: onChanged,
      color: const Color(0xFF1E1E2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        _menuItem(SortOption.priority, 'Por prioridad', Icons.flag_outlined),
        _menuItem(SortOption.dateNewest, 'Más reciente', Icons.arrow_downward),
        _menuItem(SortOption.dateOldest, 'Más antigua', Icons.arrow_upward),
        _menuItem(SortOption.title, 'Título A-Z', Icons.sort_by_alpha),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF3A3A50), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sort_rounded, size: 14, color: Colors.white54),
            const SizedBox(width: 5),
            Text(
              _label,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(width: 3),
            const Icon(Icons.arrow_drop_down,
                size: 16, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<SortOption> _menuItem(
      SortOption value, String label, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white60),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}
