import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api.dart';

/// Next.js website. Train pages on the site call this server, which holds the RailKit key.
String webOrigin() {
  const fromEnv = String.fromEnvironment('KBC_WEB_URL');
  if (fromEnv.isNotEmpty) return fromEnv.replaceAll(RegExp(r'/+$'), '');
  if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:3002';
  return 'http://127.0.0.1:3002';
}

class SiteResult {
  const SiteResult.ok(this.data) : message = null;
  const SiteResult.fail(this.message) : data = null;

  final dynamic data;
  final String? message;
  bool get ok => message == null;
}

Future<SiteResult> webGet(String path) async {
  try {
    final response = await http.get(Uri.parse('${webOrigin()}$path'));
    return _decode(response, offline: 'Start the website on port 3002 for live train data.');
  } catch (_) {
    return const SiteResult.fail('Start the website on port 3002 for live train data.');
  }
}

Future<SiteResult> bookingGet(String path, {String? token}) async {
  try {
    final response = await http.get(Uri.parse('${bookingApiBase()}$path'), headers: _headers(token));
    return _decode(response, offline: 'Booking API looks offline. Start it on port 4000.');
  } catch (_) {
    return const SiteResult.fail('Booking API looks offline. Start it on port 4000.');
  }
}

Future<SiteResult> bookingSend(String path, String method, Map<String, dynamic> payload, {String? token}) async {
  try {
    final uri = Uri.parse('${bookingApiBase()}$path');
    final headers = {..._headers(token), 'Content-Type': 'application/json'};
    final body = jsonEncode(payload);
    final response = switch (method) {
      'PATCH' => await http.patch(uri, headers: headers, body: body),
      'PUT' => await http.put(uri, headers: headers, body: body),
      _ => await http.post(uri, headers: headers, body: body),
    };
    return _decode(response, offline: 'Booking API looks offline. Start it on port 4000.');
  } catch (_) {
    return const SiteResult.fail('Booking API looks offline. Start it on port 4000.');
  }
}

SiteResult _decode(http.Response response, {required String offline}) {
  dynamic body;
  try {
    body = jsonDecode(response.body);
  } catch (_) {
    body = null;
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    final message = body is Map ? (body['message'] ?? body['detail']) : null;
    return SiteResult.fail(message?.toString() ?? (response.statusCode >= 500 ? offline : 'Request failed (${response.statusCode})'));
  }
  if (body is Map && body['success'] == false) {
    return SiteResult.fail(body['message']?.toString() ?? 'Request failed');
  }
  if (body is Map && body.containsKey('data')) return SiteResult.ok(body['data']);
  return SiteResult.ok(body);
}

Map<String, String> _headers(String? token) {
  return {
    'Accept': 'application/json',
    if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
  };
}

List<Map<String, dynamic>> asMaps(dynamic value) {
  if (value is List) return value.map(asMap).where((item) => item.isNotEmpty).toList();
  if (value is Map) {
    for (final key in ['trains', 'results', 'items', 'data', 'cabs', 'vehicles', 'bookings', 'payouts', 'reviews', 'quotes', 'quote_requests']) {
      final nested = value[key];
      if (nested is List) return asMaps(nested);
    }
  }
  return const [];
}

String trainNumberOf(Map<String, dynamic> row) {
  final value = row['trainNumber'] ?? row['train_number'] ?? row['trainNo'] ?? row['train_no'] ?? row['number'];
  return value?.toString().replaceAll(RegExp(r'\D'), '') ?? '';
}

String trainNameOf(Map<String, dynamic> row) {
  return (row['trainName'] ?? row['train_name'] ?? row['name'] ?? 'Train').toString();
}

String firstField(Map<String, dynamic> row, List<String> keys) {
  for (final key in keys) {
    final value = row[key];
    if (value != null && value.toString().trim().isNotEmpty) return value.toString();
  }
  return '—';
}
