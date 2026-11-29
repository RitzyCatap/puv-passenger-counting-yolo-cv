import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/premium_motion.dart';
import '../services/api_service.dart';
import '../services/counting_records_service.dart';
import '../services/session_manager.dart';

enum LiveRecordsMode { overview, history, reports }

class LiveRecordsScreen extends StatefulWidget {
  final LiveRecordsMode mode;
  final VoidCallback? onStartCounting;

  const LiveRecordsScreen({
    super.key,
    required this.mode,
    this.onStartCounting,
  });

  @override
  State<LiveRecordsScreen> createState() => _LiveRecordsScreenState();
}

class _LiveRecordsScreenState extends State<LiveRecordsScreen> {
  final CountingRecordsService _service = CountingRecordsService();
  final SessionManager _session = SessionManager.instance;
  final TextEditingController _search = TextEditingController();

  CountingWorkspaceData? _data;

  bool _loading = false;
  String? _error;
  String _status = 'all';

  DateTimeRange? _dateRange;

  int _page = 0;
  static const int _pageSize = 10;

  bool get _isHistory => widget.mode == LiveRecordsMode.history;
  bool get _isReports => widget.mode == LiveRecordsMode.reports;

  String get _title {
    switch (widget.mode) {
      case LiveRecordsMode.overview:
        return 'Dashboard overview';
      case LiveRecordsMode.history:
        return 'Counting history';
      case LiveRecordsMode.reports:
        return 'Reports and analytics';
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LiveRecordsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.mode != widget.mode) {
      _search.clear();
      _status = 'all';
      _dateRange = null;
      _page = 0;
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;

    final token = _session.accessToken;

    if (token == null) {
      setState(() {
        _error = 'Authentication is required.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _service.load(token);

      if (!mounted || _session.accessToken != token) return;

      setState(() {
        _data = data;
        _page = 0;
      });
    } on ApiException catch (error) {
      if (!mounted || _session.accessToken != token) return;

      if (error.statusCode == 401) {
        _session.clearSession();
        return;
      }

      setState(() {
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to retrieve counting records.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unavailable';

    final local = date.toLocal();

    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '${local.year}-$month-$day $hour:$minute';
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();

    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _dateRange,
    );

    if (!mounted || selected == null) return;

    setState(() {
      _dateRange = selected;
      _page = 0;
    });
  }

  List<CountingRecord> _filteredRecords(List<CountingRecord> records) {
    final query = _search.text.trim().toLowerCase();

    return records.where((record) {
      final matchesSearch =
          record.id.toString().contains(query) ||
          record.puvType.toLowerCase().contains(query) ||
          record.operatorName.toLowerCase().contains(query);

      final matchesStatus = _status == 'all' || record.status == _status;

      bool matchesDate = true;

      if (_dateRange != null) {
        final date = record.processedAt?.toLocal();

        final end = _dateRange!.end;

        final exclusiveEnd = DateTime(end.year, end.month, end.day + 1);

        matchesDate =
            date != null &&
            !date.isBefore(_dateRange!.start) &&
            date.isBefore(exclusiveEnd);
      }

      return matchesSearch && matchesStatus && matchesDate;
    }).toList();
  }

  void _showDetails(CountingRecord record) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Counting record #${record.id}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Recorded by: ${record.operatorName}'),
                const SizedBox(height: 12),
                Text('PUV: ${record.puvType}'),
                const SizedBox(height: 12),
                Text('Passengers: ${record.passengers}'),
                const SizedBox(height: 12),
                Text(
                  'Threshold: '
                  '${(record.threshold * 100).toStringAsFixed(0)}%',
                ),
                const SizedBox(height: 12),
                Text('Status: ${record.status}'),
                const SizedBox(height: 12),
                Text('Processed: ${_formatDate(record.processedAt)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _panel(Widget child) {
    return PremiumSurface(
      padding: const EdgeInsets.all(20),
      color: AppColors.surface,
      borderColor: AppColors.border,
      radius: 16,
      child: child,
    );
  }

  Widget _heading(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      ),
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.primary, size: 23),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 32,
                letterSpacing: -1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 28,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.chartGreen,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statistics(CountingWorkspaceData data, double width) {
    final cards = [
      _stat('Counting records', '${data.records.length}', Icons.history),
      _stat(
        'Passengers counted',
        '${data.totalPassengers}',
        Icons.people_outline,
      ),
      _stat(
        'Registered PUVs',
        '${data.vehicles.length}',
        Icons.directions_bus_outlined,
      ),
      _stat(
        'Completed counts',
        '${data.completedRecords.length}',
        Icons.check_circle_outline,
      ),
    ];

    final columns = width >= 1000
        ? 4
        : width >= 360
        ? 2
        : 1;

    final cardWidth = (width - 14 * (columns - 1)) / columns;

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: cards.map((card) {
        return SizedBox(width: cardWidth, child: card);
      }).toList(),
    );
  }

  Widget _filters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() => _page = 0),
          decoration: const InputDecoration(
            hintText: 'Search record ID, PUV or operator',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 180,
              child: DropdownButton<String>(
                value: _status,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All statuses')),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('Completed'),
                  ),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(
                    value: 'processing',
                    child: Text('Processing'),
                  ),
                  DropdownMenuItem(value: 'failed', child: Text('Failed')),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _status = value;
                    _page = 0;
                  });
                },
              ),
            ),
            OutlinedButton.icon(
              onPressed: _selectDateRange,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _dateRange == null
                    ? 'Select date range'
                    : '${_formatDate(_dateRange!.start).split(' ').first}'
                          ' - '
                          '${_formatDate(_dateRange!.end).split(' ').first}',
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _search.clear();
                  _status = 'all';
                  _dateRange = null;
                  _page = 0;
                });
              },
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _recordsTable(List<CountingRecord> records) {
    if (records.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'No matching counting records.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Record ID')),
          DataColumn(label: Text('PUV type')),
          DataColumn(label: Text('Passengers')),
          DataColumn(label: Text('Threshold')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Processed date')),
          DataColumn(label: Text('Actions')),
        ],
        rows: records.map((record) {
          return DataRow(
            cells: [
              DataCell(Text('#${record.id}')),
              DataCell(Text(record.puvType)),
              DataCell(
                Text(
                  '${record.passengers}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              DataCell(Text('${(record.threshold * 100).toStringAsFixed(0)}%')),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: record.completed
                        ? AppColors.successLight
                        : record.status == 'failed'
                        ? AppColors.errorLight
                        : AppColors.warningLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    record.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: record.completed
                          ? AppColors.success
                          : record.status == 'failed'
                          ? AppColors.error
                          : AppColors.warning,
                    ),
                  ),
                ),
              ),
              DataCell(Text(_formatDate(record.processedAt))),
              DataCell(
                IconButton(
                  tooltip: 'View record',
                  onPressed: () => _showDetails(record),
                  icon: const Icon(Icons.visibility_outlined),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _history(CountingWorkspaceData data) {
    final records = _filteredRecords(data.records);

    final pages = records.isEmpty ? 1 : (records.length / _pageSize).ceil();

    final currentPage = _page >= pages ? pages - 1 : _page;

    final visible = records
        .skip(currentPage * _pageSize)
        .take(_pageSize)
        .toList();

    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Counting records'),
          const SizedBox(height: 18),
          _filters(),
          const SizedBox(height: 18),
          _recordsTable(visible),
          const Divider(),
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('${records.length} matching records'),
              IconButton(
                onPressed: currentPage > 0
                    ? () => setState(() => _page = currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${currentPage + 1} / $pages'),
              IconButton(
                onPressed: currentPage + 1 < pages
                    ? () => setState(() => _page = currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overview(CountingWorkspaceData data) {
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('Recent counting activity'),
          const SizedBox(height: 16),
          _recordsTable(data.records.take(5).toList()),
          if (widget.onStartCounting != null) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: widget.onStartCounting,
              icon: const Icon(Icons.add),
              label: const Text('New passenger count'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reports(CountingWorkspaceData data) {
    final grouped = <String, int>{};
    final sessions = <String, int>{};

    for (final record in data.completedRecords) {
      grouped.update(
        record.puvType,
        (value) => value + record.passengers,
        ifAbsent: () => record.passengers,
      );

      sessions.update(record.puvType, (value) => value + 1, ifAbsent: () => 1);
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final highest = entries.isEmpty ? 0 : entries.first.value;

    return Column(
      children: [
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Passenger counting summary'),
              const SizedBox(height: 16),
              Text(
                'Total completed counts: '
                '${data.completedRecords.length}',
              ),
              const SizedBox(height: 10),
              Text(
                'Average passengers per completed count: '
                '${data.averagePassengers.toStringAsFixed(1)}',
              ),
              const SizedBox(height: 10),
              Text('Failed records: ${data.failedRecords}'),
              const SizedBox(height: 12),
              const Text(
                'Passenger totals represent detections across '
                'saved images, not unique passengers.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Passengers by PUV type'),
              const SizedBox(height: 18),
              if (entries.isEmpty)
                const Text('No completed counting records.')
              else
                ...entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.key}: ${entry.value} passengers',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${sessions[entry.key]} completed counts',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        PremiumChartBar(
                          value: highest == 0 ? 0.0 : entry.value / highest,
                          color: AppColors.chartGreen,
                          backgroundColor: AppColors.surfaceAlt,
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 600 ? 16.0 : 28.0;

        final width = constraints.maxWidth - padding * 2;

        final data = _data;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _session.isAdmin
                    ? 'Showing system-wide counting records.'
                    : 'Showing your own counting records.',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              if (_loading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 20),
              ],
              if (_error != null) ...[
                _panel(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                      TextButton(
                        onPressed: _loading ? null : _load,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              if (data != null) ...[
                _statistics(data, width > 0 ? width : 1),
                const SizedBox(height: 24),
                if (_isHistory)
                  _history(data)
                else if (_isReports)
                  _reports(data)
                else
                  _overview(data),
              ],
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
