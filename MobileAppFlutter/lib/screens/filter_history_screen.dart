import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/navigation_helpers.dart';

class FiltrationHistoryScreen extends StatefulWidget {
  const FiltrationHistoryScreen({super.key});

  @override
  State<FiltrationHistoryScreen> createState() =>
      _FiltrationHistoryScreenState();
}

class _FiltrationHistoryScreenState extends State<FiltrationHistoryScreen> {
  String _stage = 'All';
  String _range = '30 days';
  String _query = '';
  bool _selectionMode = false;
  final Set<String> _selected = {};
  final Set<String> _archived = {};
  final Set<String> _deleted = {};

  List<_FiltrationRecord> get _records {
    final cutoff = switch (_range) {
      '7 days' => DateTime(2026, 10, 20),
      '30 days' => DateTime(2026, 9, 27),
      '90 days' => DateTime(2026, 7, 29),
      _ => DateTime(2000),
    };
    return _sampleFiltrations.where((record) {
      final matchesStage = _stage == 'All' || record.stage == _stage;
      final matchesQuery =
          _query.isEmpty ||
          record.number.contains(_query) ||
          record.dateLabel.toLowerCase().contains(_query.toLowerCase());
      return matchesStage &&
          matchesQuery &&
          !record.date.isBefore(cutoff) &&
          !_archived.contains(record.number) &&
          !_deleted.contains(record.number);
    }).toList();
  }

  void _toggleSelection(String number) {
    setState(() {
      if (!_selected.add(number)) _selected.remove(number);
    });
  }

  void _finishBulkAction(Set<String> destination) {
    setState(() {
      destination.addAll(_selected);
      _selected.clear();
      _selectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _selectionMode ? 'Exit selection' : 'Back',
          onPressed: () => setState(() {
            if (_selectionMode) {
              _selectionMode = false;
              _selected.clear();
            } else {
              Navigator.maybePop(context);
            }
          }),
          icon: _selectionMode
              ? const Icon(Icons.check_circle, color: AppColors.accent)
              : const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        title: const Text('Filtration History'),
        actions: [
          if (!_selectionMode)
            TextButton(
              onPressed: () => setState(() => _selectionMode = true),
              child: const Text('Edit'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_selectionMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: _HistorySegments(
                value: _stage,
                labels: const ['All', 'Pre', 'Post'],
                onChanged: (value) => setState(() => _stage = value),
              ),
            ),
          Expanded(
            child: _records.isEmpty
                ? Center(
                    child: Text(
                      'No filtration records match these filters.',
                      style: TextStyle(color: AppColors.muted),
                      textAlign: TextAlign.center,
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
                    child: Column(
                      children: [
                        for (final record in _records) ...[
                          _SelectableHistoryTile(
                            title: 'Filtration #${record.number}',
                            date: record.dateLabel,
                            trailing: 'View Filtration Details →',
                            selected: _selected.contains(record.number),
                            selectionMode: _selectionMode,
                            onTap: () {
                              if (_selectionMode) {
                                _toggleSelection(record.number);
                              } else {
                                pushPage(
                                  context,
                                  FiltrationHistoryDetailsScreen(
                                    record: record,
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _selectionMode
          ? _HistorySelectionToolbar(
              allSelected:
                  _selected.length == _records.length && _records.isNotEmpty,
              canAct: _selected.isNotEmpty,
              onToggleAll: () => setState(() {
                if (_selected.length == _records.length) {
                  _selected.clear();
                } else {
                  _selected
                    ..clear()
                    ..addAll(_records.map((record) => record.number));
                }
              }),
              onArchive: () => _finishBulkAction(_archived),
              onDelete: () => _finishBulkAction(_deleted),
            )
          : _HistorySearchBar(
              hint: 'Search date or filtration number',
              range: _range,
              onSearchChanged: (value) => setState(() => _query = value.trim()),
              onRangeChanged: (value) => setState(() => _range = value),
            ),
    );
  }
}

class FiltrationHistoryDetailsScreen extends StatelessWidget {
  const FiltrationHistoryDetailsScreen({super.key, required this.record});

  final _FiltrationRecord record;

  @override
  Widget build(BuildContext context) => DetailScaffold(
    title: 'Filtration #${record.number}',
    children: [
      surfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtration Report Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const Divider(height: 30),
            _ReportComparison(pre: record.prePh, post: record.postPh),
            const SizedBox(height: 18),
            _ReportComparison(
              pre: record.preTurbidity,
              post: record.postTurbidity,
            ),
            const SizedBox(height: 18),
            _ReportComparison(
              pre: record.preTemperature,
              post: record.postTemperature,
            ),
            const SizedBox(height: 18),
            _ReportComparison(pre: record.preTds, post: record.postTds),
            const Divider(height: 30),
            Text(
              'Monitored at ${record.dateLabel}',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      surfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Report Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              'Filtration #${record.number} reduced pH from ${record.prePh} to ${record.postPh}, temperature from ${record.preTemperature} to ${record.postTemperature}, and TDS from ${record.preTds} to ${record.postTds}. The turbidity reading decreased from ${record.preTurbidity} to ${record.postTurbidity}.',
              style: const TextStyle(height: 1.35),
            ),
            const SizedBox(height: 14),
            Text(
              'Note: These parameters are not the sole basis for determining whether the water is safe to drink.',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        label: 'Go Back to Monitoring Page',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class MaintenanceHistoryScreen extends StatefulWidget {
  const MaintenanceHistoryScreen({super.key});

  @override
  State<MaintenanceHistoryScreen> createState() =>
      _MaintenanceHistoryScreenState();
}

class _MaintenanceHistoryScreenState extends State<MaintenanceHistoryScreen> {
  String _query = '';
  String _status = 'Total';
  bool _selectionMode = false;
  final Set<String> _selected = {};
  final Set<String> _archived = {};
  final Set<String> _deleted = {};

  List<_MaintenanceRecord> get _records => _sampleMaintenance.where((record) {
    final matchesQuery =
        _query.isEmpty ||
        record.number.contains(_query) ||
        record.date.toLowerCase().contains(_query.toLowerCase());
    final matchesStatus =
        _status == 'Total' ||
        (_status == 'Completed' && record.replacementCompleted == true) ||
        (_status == 'Pending' && record.replacementCompleted != true);
    return matchesQuery &&
        matchesStatus &&
        !_archived.contains(record.number) &&
        !_deleted.contains(record.number);
  }).toList();

  void _toggleSelection(String number) {
    setState(() {
      if (!_selected.add(number)) _selected.remove(number);
    });
  }

  void _finishBulkAction(Set<String> destination) {
    setState(() {
      destination.addAll(_selected);
      _selected.clear();
      _selectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _selectionMode ? 'Exit selection' : 'Back',
          onPressed: () => setState(() {
            if (_selectionMode) {
              _selectionMode = false;
              _selected.clear();
            } else {
              Navigator.maybePop(context);
            }
          }),
          icon: _selectionMode
              ? const Icon(Icons.check_circle, color: AppColors.accent)
              : const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
        ),
        title: const Text('Maintenance History'),
        actions: [
          if (!_selectionMode)
            TextButton(
              onPressed: () => setState(() => _selectionMode = true),
              child: const Text('Edit'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: surfaceCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No. of Maintenance Report',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const Divider(height: 30),
                  Row(
                    children: [
                      _MaintenanceCount(value: '100', label: 'Total Records'),
                      _MaintenanceCount(value: '10', label: 'Pending'),
                      _MaintenanceCount(value: '90', label: 'Completed'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: _HistorySegments(
              value: _status,
              labels: const ['Total', 'Pending', 'Completed'],
              onChanged: (value) => setState(() => _status = value),
            ),
          ),
          Expanded(
            child: _records.isEmpty
                ? Center(
                    child: Text(
                      'No maintenance records match these filters.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
                    itemCount: _records.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final record = _records[index];
                      final completed = record.replacementCompleted == true;
                      return _SelectableHistoryTile(
                        title: 'Maintenance #${record.number}',
                        date: record.date,
                        trailing: completed ? 'Completed' : 'Pending',
                        trailingColor: completed
                            ? AppColors.accent
                            : AppColors.danger,
                        selected: _selected.contains(record.number),
                        selectionMode: _selectionMode,
                        onTap: () {
                          if (_selectionMode) {
                            _toggleSelection(record.number);
                          } else {
                            pushPage(
                              context,
                              MaintenanceHistoryDetailsScreen(record: record),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _selectionMode
          ? _HistorySelectionToolbar(
              allSelected:
                  _selected.length == _records.length && _records.isNotEmpty,
              canAct: _selected.isNotEmpty,
              onToggleAll: () => setState(() {
                if (_selected.length == _records.length) {
                  _selected.clear();
                } else {
                  _selected
                    ..clear()
                    ..addAll(_records.map((record) => record.number));
                }
              }),
              onArchive: () => _finishBulkAction(_archived),
              onDelete: () => _finishBulkAction(_deleted),
            )
          : _HistorySearchBar(
              hint: 'Search date or maintenance number',
              range: null,
              onSearchChanged: (value) => setState(() => _query = value.trim()),
            ),
    );
  }
}

class MaintenanceHistoryDetailsScreen extends StatefulWidget {
  const MaintenanceHistoryDetailsScreen({super.key, required this.record});

  final _MaintenanceRecord record;

  @override
  State<MaintenanceHistoryDetailsScreen> createState() =>
      _MaintenanceHistoryDetailsScreenState();
}

class _MaintenanceHistoryDetailsScreenState
    extends State<MaintenanceHistoryDetailsScreen> {
  late bool? _replacementCompleted;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _replacementCompleted = widget.record.replacementCompleted;
    _notesController = TextEditingController(text: widget.record.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  bool get _isCompleted => widget.record.replacementCompleted == true;

  void _submit() {
    if (_replacementCompleted == null || _isCompleted) return;
    setState(() {
      widget.record.replacementCompleted = _replacementCompleted;
      widget.record.submittedAt = DateTime.now();
      widget.record.notes = _notesController.text.trim();
    });
  }

  void _selectReplacement(bool completed) {
    setState(() {
      _replacementCompleted = completed;
      widget.record.submittedAt = null;
    });
  }

  @override
  Widget build(BuildContext context) => DetailScaffold(
    title: 'Maintenance #${widget.record.number}',
    children: [
      surfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Maintenance Report',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  _isCompleted ? 'Completed' : 'Required',
                  style: TextStyle(
                    color: _isCompleted ? AppColors.accent : AppColors.danger,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            Text(
              _isCompleted
                  ? 'The replacement of filtration has been already conducted.'
                  : 'This notification documents the need of replacement of filter materials. Based on the post-filtration report it is recommended that the filtration media needs to be replaced.',
              style: TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 12),
            Text(
              'Notified at ${widget.record.notifiedAt ?? widget.record.date}',
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      surfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Maintenance Documentation',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const Divider(height: 28),
            if (_isCompleted)
              Column(
                children: [
                  _MaintenanceStatusRow(
                    label: 'Status',
                    value: 'Completed',
                    valueColor: AppColors.accent,
                  ),
                  const SizedBox(height: 14),
                  _MaintenanceStatusRow(
                    label: 'Date',
                    value: _formatLongDate(widget.record.submittedAt!),
                  ),
                  const SizedBox(height: 14),
                  _MaintenanceStatusRow(
                    label: 'Confirmation',
                    value: 'Yes',
                    valueColor: AppColors.accent,
                  ),
                  const Divider(height: 28),
                  Text(
                    'Recorded at ${_formatRecordedDateTime(widget.record.submittedAt!)}',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              )
            else ...[
              const Text(
                'Please confirm whether the filter replacement has been conducted.',
                style: TextStyle(height: 1.4),
              ),
              const SizedBox(height: 14),
              _MaintenanceChoice(
                title: 'Yes, replacement completed',
                subtitle: 'Proceed to record replacement details.',
                selected: _replacementCompleted == true,
                onTap: () => _selectReplacement(true),
              ),
              const SizedBox(height: 10),
              _MaintenanceChoice(
                title: 'No, not yet recorded',
                subtitle: 'Keep the maintenance status pending.',
                selected: _replacementCompleted == false,
                onTap: () => _selectReplacement(false),
              ),
              if (widget.record.submittedAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Recorded at ${_formatRecordedDateTime(widget.record.submittedAt!)}. Status remains pending.',
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
              if (_replacementCompleted == true) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 3,
                  onChanged: (value) => widget.record.notes = value,
                  decoration: const InputDecoration(
                    hintText: 'Additional Notes (Optional)',
                    filled: true,
                    border: InputBorder.none,
                  ),
                ),
              ],
              const Divider(height: 28),
              PrimaryButton(
                label: 'Submit',
                onPressed: _replacementCompleted == null ? null : _submit,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        label: 'Go Back to Filter Page',
        onPressed: () => Navigator.maybePop(context),
      ),
    ],
  );
}

class _MaintenanceChoice extends StatelessWidget {
  const _MaintenanceChoice({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Row(
      children: [
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: AppColors.accent,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MaintenanceStatusRow extends StatelessWidget {
  const _MaintenanceStatusRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
      ),
      Text(
        value,
        style: TextStyle(fontWeight: FontWeight.w700, color: valueColor),
      ),
    ],
  );
}

String _formatLongDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _formatRecordedDateTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour < 12 ? 'am' : 'pm';
  return '${date.day}/${date.month}/${date.year % 100}, $hour:$minute $period';
}

class _HistorySegments extends StatelessWidget {
  const _HistorySegments({
    required this.value,
    required this.labels,
    required this.onChanged,
  });

  final String value;
  final List<String> labels;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
    ),
    padding: const EdgeInsets.all(4),
    child: Row(
      children: [
        for (final label in labels)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => onChanged(label),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == label ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: value == label ? AppColors.header : AppColors.muted,
                    fontSize: 14,
                    fontWeight: value == label
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _SelectableHistoryTile extends StatelessWidget {
  const _SelectableHistoryTile({
    required this.title,
    required this.date,
    required this.selected,
    required this.selectionMode,
    required this.onTap,
    this.trailing,
    this.trailingColor,
  });

  final String title;
  final String date;
  final String? trailing;
  final Color? trailingColor;
  final bool selected;
  final bool selectionMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (selectionMode) ...[
        SizedBox(
          width: 36,
          child: Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: AppColors.accent,
            size: selected ? 20 : 21,
          ),
        ),
      ],
      Expanded(
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (trailing != null)
                        Text(
                          trailing!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: trailingColor ?? AppColors.accent,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    date,
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _HistorySelectionToolbar extends StatelessWidget {
  const _HistorySelectionToolbar({
    required this.allSelected,
    required this.canAct,
    required this.onToggleAll,
    required this.onArchive,
    required this.onDelete,
  });

  final bool allSelected;
  final bool canAct;
  final VoidCallback onToggleAll;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.headerBorder)),
      ),
      child: Row(
        children: [
          OutlinedButton(
            onPressed: onToggleAll,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.foreground,
              backgroundColor: AppColors.surfaceRaised,
              side: BorderSide(color: AppColors.headerBorder),
            ),
            child: Text(allSelected ? 'Deselect All' : 'Select All'),
          ),
          const Spacer(),
          IconButton.filledTonal(
            tooltip: 'Archive selected',
            onPressed: canAct ? onArchive : null,
            style: IconButton.styleFrom(foregroundColor: AppColors.accent),
            icon: const Icon(Icons.archive_outlined),
          ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            tooltip: 'Delete selected',
            onPressed: canAct ? onDelete : null,
            style: IconButton.styleFrom(foregroundColor: AppColors.accent),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    ),
  );
}

class _HistorySearchBar extends StatelessWidget {
  const _HistorySearchBar({
    required this.hint,
    required this.onSearchChanged,
    this.range,
    this.onRangeChanged,
  });

  final String hint;
  final String? range;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String>? onRangeChanged;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.headerBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                filled: true,
                fillColor: AppColors.surfaceRaised,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (range != null && onRangeChanged != null) ...[
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              tooltip: 'Filter by date range',
              initialValue: range,
              onSelected: onRangeChanged,
              itemBuilder: (context) => const [
                PopupMenuItem(value: '7 days', child: Text('7 days')),
                PopupMenuItem(value: '30 days', child: Text('30 days')),
                PopupMenuItem(
                  value: '90 days',
                  child: Text('More than 30 days'),
                ),
                PopupMenuItem(value: 'All dates', child: Text('All dates')),
              ],
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.tune_rounded, color: AppColors.accent),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _MaintenanceCount extends StatelessWidget {
  const _MaintenanceCount({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
        ),
        Text(label, style: TextStyle(color: AppColors.muted, fontSize: 13)),
      ],
    ),
  );
}

class _ReportComparison extends StatelessWidget {
  const _ReportComparison({required this.pre, required this.post});

  final String pre;
  final String post;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _ReportReading(value: pre, label: 'Pre-Filtration'),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
      ),
      Expanded(
        child: _ReportReading(value: post, label: 'Post-Filtration'),
      ),
    ],
  );
}

class _ReportReading extends StatelessWidget {
  const _ReportReading({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
      ),
      Text(label, style: const TextStyle(fontSize: 14)),
    ],
  );
}

class _FiltrationRecord {
  const _FiltrationRecord({
    required this.number,
    required this.date,
    required this.dateLabel,
    required this.stage,
    required this.prePh,
    required this.postPh,
    required this.preTemperature,
    required this.postTemperature,
    required this.preTurbidity,
    required this.postTurbidity,
    required this.preTds,
    required this.postTds,
  });

  final String number;
  final DateTime date;
  final String dateLabel;
  final String stage;
  final String prePh;
  final String postPh;
  final String preTemperature;
  final String postTemperature;
  final String preTurbidity;
  final String postTurbidity;
  final String preTds;
  final String postTds;
}

final _sampleFiltrations = [
  _FiltrationRecord(
    number: '135',
    date: DateTime(2026, 10, 26, 20, 30),
    dateLabel: '26/10/26, 8:30 pm',
    stage: 'Post',
    prePh: '9.0 pH',
    postPh: '6.5 pH',
    preTemperature: '27.6 °C',
    postTemperature: '27.3 °C',
    preTurbidity: '6.0 NTU',
    postTurbidity: '5.8 NTU',
    preTds: '280 mg/L',
    postTds: '180 mg/L',
  ),
  _FiltrationRecord(
    number: '134',
    date: DateTime(2026, 10, 26, 19, 45),
    dateLabel: '26/10/26, 7:45 pm',
    stage: 'Post',
    prePh: '9.0 pH',
    postPh: '6.5 pH',
    preTemperature: '27.6 °C',
    postTemperature: '27.3 °C',
    preTurbidity: '6.0 NTU',
    postTurbidity: '5.8 NTU',
    preTds: '280 mg/L',
    postTds: '180 mg/L',
  ),
  _FiltrationRecord(
    number: '133',
    date: DateTime(2026, 10, 26, 19),
    dateLabel: '26/10/26, 7:00 pm',
    stage: 'Pre',
    prePh: '9.3 pH',
    postPh: '7.2 pH',
    preTemperature: '27.4 °C',
    postTemperature: '27.1 °C',
    preTurbidity: '4.1 NTU',
    postTurbidity: '1.8 NTU',
    preTds: '320 mg/L',
    postTds: '190 mg/L',
  ),
  _FiltrationRecord(
    number: '132',
    date: DateTime(2026, 10, 26, 18, 30),
    dateLabel: '26/10/26, 6:30 pm',
    stage: 'Post',
    prePh: '8.7 pH',
    postPh: '7.1 pH',
    preTemperature: '27.2 °C',
    postTemperature: '27.0 °C',
    preTurbidity: '3.2 NTU',
    postTurbidity: '1.2 NTU',
    preTds: '300 mg/L',
    postTds: '175 mg/L',
  ),
  _FiltrationRecord(
    number: '131',
    date: DateTime(2026, 10, 26, 18),
    dateLabel: '26/10/26, 6:00 pm',
    stage: 'Pre',
    prePh: '9.1 pH',
    postPh: '7.0 pH',
    preTemperature: '27.0 °C',
    postTemperature: '26.8 °C',
    preTurbidity: '3.8 NTU',
    postTurbidity: '1.1 NTU',
    preTds: '310 mg/L',
    postTds: '185 mg/L',
  ),
  _FiltrationRecord(
    number: '130',
    date: DateTime(2026, 10, 26, 17, 15),
    dateLabel: '26/10/26, 5:15 pm',
    stage: 'Post',
    prePh: '8.5 pH',
    postPh: '7.2 pH',
    preTemperature: '26.8 °C',
    postTemperature: '26.6 °C',
    preTurbidity: '2.7 NTU',
    postTurbidity: '0.9 NTU',
    preTds: '290 mg/L',
    postTds: '180 mg/L',
  ),
  _FiltrationRecord(
    number: '129',
    date: DateTime(2026, 10, 26, 17, 15),
    dateLabel: '26/10/26, 5:15 pm',
    stage: 'Pre',
    prePh: '8.5 pH',
    postPh: '7.2 pH',
    preTemperature: '26.2 °C',
    postTemperature: '26.0 °C',
    preTurbidity: '1.4 NTU',
    postTurbidity: '0.8 NTU',
    preTds: '280 mg/L',
    postTds: '180 mg/L',
  ),
];

class _MaintenanceRecord {
  _MaintenanceRecord({
    required this.number,
    required this.date,
    this.notifiedAt,
    this.replacementCompleted,
    this.submittedAt,
  });

  final String number;
  final String date;
  final String? notifiedAt;
  bool? replacementCompleted;
  DateTime? submittedAt;
  String notes = '';
}

final _sampleMaintenance = [
  _MaintenanceRecord(
    number: '135',
    date: '26/10/26, 8:30 pm',
    notifiedAt: '2/11/26, 4:55 pm',
  ),
  _MaintenanceRecord(
    number: '134',
    date: '26/10/26, 7:45 pm',
    notifiedAt: '1/11/26, 11:10 am',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 11, 1, 11, 43),
  ),
  _MaintenanceRecord(
    number: '133',
    date: '26/10/26, 7:00 pm',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 10, 30, 15),
  ),
  _MaintenanceRecord(
    number: '132',
    date: '26/10/26, 6:30 pm',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 10, 29, 13, 45),
  ),
  _MaintenanceRecord(
    number: '131',
    date: '26/10/26, 6:00 pm',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 10, 28, 10, 30),
  ),
  _MaintenanceRecord(
    number: '130',
    date: '26/10/26, 5:15 pm',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 10, 27, 8),
  ),
  _MaintenanceRecord(
    number: '129',
    date: '26/10/26, 5:15 pm',
    replacementCompleted: true,
    submittedAt: DateTime(2026, 10, 26, 17, 15),
  ),
];
