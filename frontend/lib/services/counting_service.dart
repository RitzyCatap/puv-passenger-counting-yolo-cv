import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import '../widgets/detection_results.dart';
import 'api_service.dart';

class CountingService {
  final http.Client _client;

  CountingService({http.Client? client}) : _client = client ?? http.Client();

  Future<PassengerDetectionResult> processImage({
    required Uint8List imageBytes,
    required double confidenceThreshold,
    required String accessToken,
    required int puvId,
  }) async {
    try {
      final response = await _client
          .post(
            ApiConfig.endpoint('/api/counting-records'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: jsonEncode({
              'image_base64': base64Encode(imageBytes),
              'confidence_threshold': confidenceThreshold,
              'puv_id': puvId,
            }),
          )
          .timeout(ApiConfig.detectionTimeout);

      if (response.statusCode != 201) {
        String message = 'Unable to process the image.';

        try {
          final error = jsonDecode(response.body);

          if (error is Map && error['detail'] is String) {
            message = error['detail'] as String;
          }
        } catch (_) {}

        throw ApiException(message: message, statusCode: response.statusCode);
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic> || data['status'] != 'completed') {
        throw const FormatException('Invalid counting response.');
      }

      final rawDetections = data['detections'];

      if (rawDetections is! List) {
        throw const FormatException('Invalid detections.');
      }

      final detections = rawDetections.map<DetectedPerson>((item) {
        return DetectedPerson(
          confidence: (item['confidence'] as num).toDouble(),
          x1: (item['x1'] as num).toDouble(),
          y1: (item['y1'] as num).toDouble(),
          x2: (item['x2'] as num).toDouble(),
          y2: (item['y2'] as num).toDouble(),
        );
      }).toList();

      if (data['passenger_count'] != detections.length) {
        throw const FormatException('Passenger count mismatch.');
      }

      final width = (data['image_width'] as num).toDouble();
      final height = (data['image_height'] as num).toDouble();

      final normalizedImage = base64Decode(data['image_base64'] as String);

      if (width <= 0 || height <= 0 || normalizedImage.isEmpty) {
        throw const FormatException('Invalid result image.');
      }

      for (final detection in detections) {
        if (detection.confidence < 0 ||
            detection.confidence > 1 ||
            detection.x1 < 0 ||
            detection.y1 < 0 ||
            detection.x2 > width ||
            detection.y2 > height ||
            detection.x2 <= detection.x1 ||
            detection.y2 <= detection.y1) {
          throw const FormatException('Invalid bounding box.');
        }
      }

      return PassengerDetectionResult(
        imageBytes: normalizedImage,
        imageWidth: width,
        imageHeight: height,
        confidenceThreshold: (data['confidence_threshold'] as num).toDouble(),
        detections: detections,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        message: 'Detection request timed out. Check counting history before retrying.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Unable to connect to the server. Please check the backend.',
      );
    } catch (_) {
      throw const ApiException(
        message: 'The server returned an invalid detection result.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
