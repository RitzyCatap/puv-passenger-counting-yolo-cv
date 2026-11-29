import 'api_service.dart';
import 'puv_service.dart';
import '../models/puv_model.dart';

class CountingRecord {
  final int id;
  final int userId;
  final String operatorName;
  final String puvType;
  final int passengers;
  final double threshold;
  final DateTime? processedAt;
  final String status;

  const CountingRecord({
    required this.id,
    required this.userId,
    required this.operatorName,
    required this.puvType,
    required this.passengers,
    required this.threshold,
    required this.processedAt,
    required this.status,
  });

  factory CountingRecord.fromJson(Map<String, dynamic> json) {
    return CountingRecord(
      id: json['count_id'] as int,
      userId: json['user_id'] as int,
      operatorName: json['operator_name'] as String? ?? 'Unknown',
      puvType: json['puv_type'] as String? ?? 'Unassigned PUV',
      passengers: json['passenger_count'] as int,
      threshold: (json['confidence_threshold'] as num).toDouble(),
      processedAt: DateTime.tryParse(json['processed_at']?.toString() ?? ''),
      status: json['status'] as String,
    );
  }

  bool get completed => status == 'completed';
}

class CountingWorkspaceData {
  final List<CountingRecord> records;
  final List<PuvModel> vehicles;

  const CountingWorkspaceData({required this.records, required this.vehicles});

  List<CountingRecord> get completedRecords =>
      records.where((record) => record.completed).toList();

  int get totalPassengers => completedRecords.fold<int>(
    0,
    (total, record) => total + record.passengers,
  );

  int get failedRecords =>
      records.where((record) => record.status == 'failed').length;

  double get averagePassengers =>
      completedRecords.isEmpty ? 0 : totalPassengers / completedRecords.length;
}

class CountingRecordsService {
  final ApiService _api = ApiService();
  final PuvService _puvs = PuvService();

  Future<List<CountingRecord>> getRecords(String token) async {
    final records = <CountingRecord>[];
    final seenIds = <int>{};

    const limit = 200;
    int offset = 0;

    while (true) {
      final response = await _api.get(
        '/api/counting-records?limit=$limit&offset=$offset',
        accessToken: token,
      );

      if (response is! List) {
        throw const ApiException(message: 'Invalid counting history response.');
      }

      for (final item in response) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid counting record.');
        }

        final record = CountingRecord.fromJson(item);

        if (seenIds.add(record.id)) {
          records.add(record);
        }
      }

      if (response.length < limit) break;

      offset += limit;
    }

    records.sort((a, b) => b.id.compareTo(a.id));

    return records;
  }

  Future<CountingWorkspaceData> load(String token) async {
    final records = await getRecords(token);

    final vehicles = await _puvs.getPuvs(accessToken: token);

    return CountingWorkspaceData(records: records, vehicles: vehicles);
  }

  void dispose() {
    _api.dispose();
    _puvs.dispose();
  }
}
