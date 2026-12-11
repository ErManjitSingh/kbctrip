import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Booking API used by the guest app.
/// Override for a physical phone:
/// `flutter run --dart-define=KBC_BOOKING_API_URL=http://192.168.1.10:4000/api`
String bookingApiBase() {
  const fromEnv = String.fromEnvironment('KBC_BOOKING_API_URL');
  if (fromEnv.isNotEmpty) return fromEnv.replaceAll(RegExp(r'/+$'), '');
  if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:4000/api';
  return 'http://127.0.0.1:4000/api';
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiResult<T> {
  const ApiResult.ok(this.data) : offline = false;
  const ApiResult.offline() : data = null, offline = true;

  final T? data;
  final bool offline;
}

class MarketplaceProperty {
  const MarketplaceProperty({
    required this.id,
    required this.name,
    required this.slug,
    required this.city,
    required this.state,
    required this.country,
    required this.photos,
    required this.currency,
    required this.startingPriceMinor,
  });

  final String id;
  final String name;
  final String slug;
  final String? city;
  final String? state;
  final String country;
  final List<String> photos;
  final String currency;
  final int? startingPriceMinor;

  factory MarketplaceProperty.fromJson(dynamic raw) {
    final json = asMap(raw);
    return MarketplaceProperty(
      id: asString(json['id']) ?? '',
      name: asString(json['name']) ?? 'Stay',
      slug: asString(json['slug']) ?? '',
      city: asString(json['city']),
      state: asString(json['state']),
      country: asString(json['country']) ?? '',
      photos: photoList(json['photos']),
      currency: asString(json['currency']) ?? 'INR',
      startingPriceMinor: asInt(json['startingPriceMinor']),
    );
  }
}

class MarketplaceCatalog {
  const MarketplaceCatalog({required this.total, required this.properties});

  final int total;
  final List<MarketplaceProperty> properties;

  factory MarketplaceCatalog.fromJson(dynamic raw) {
    final json = asMap(raw);
    final rows = json['properties'];
    return MarketplaceCatalog(
      total: asInt(json['total']) ?? (rows is List ? rows.length : 0),
      properties: rows is List ? rows.map(MarketplaceProperty.fromJson).toList() : const [],
    );
  }
}

class PropertyDetail {
  const PropertyDetail({
    required this.name,
    required this.slug,
    required this.city,
    required this.state,
    required this.country,
    required this.description,
    required this.photos,
    required this.currency,
  });

  final String name;
  final String slug;
  final String? city;
  final String? state;
  final String country;
  final String? description;
  final List<String> photos;
  final String currency;

  factory PropertyDetail.fromJson(dynamic raw) {
    final json = asMap(raw);
    return PropertyDetail(
      name: asString(json['name']) ?? 'Stay',
      slug: asString(json['slug']) ?? '',
      city: asString(json['city']),
      state: asString(json['state']),
      country: asString(json['country']) ?? '',
      description: asString(json['description']),
      photos: photoList(json['photos']),
      currency: asString(json['currency']) ?? 'INR',
    );
  }
}

class AvailableRatePlan {
  const AvailableRatePlan({
    required this.ratePlanId,
    required this.name,
    required this.refundable,
    required this.totalMinor,
  });

  final String ratePlanId;
  final String name;
  final bool refundable;
  final int totalMinor;

  factory AvailableRatePlan.fromJson(dynamic raw) {
    final json = asMap(raw);
    return AvailableRatePlan(
      ratePlanId: asString(json['ratePlanId']) ?? asString(json['id']) ?? '',
      name: asString(json['name']) ?? 'Rate',
      refundable: json['refundable'] == true,
      totalMinor: asInt(json['totalMinor']) ?? 0,
    );
  }
}

class AvailableRoom {
  const AvailableRoom({
    required this.roomTypeId,
    required this.name,
    required this.maxOccupancy,
    required this.ratePlans,
  });

  final String roomTypeId;
  final String name;
  final int maxOccupancy;
  final List<AvailableRatePlan> ratePlans;

  factory AvailableRoom.fromJson(dynamic raw) {
    final json = asMap(raw);
    final plans = json['ratePlans'];
    return AvailableRoom(
      roomTypeId: asString(json['roomTypeId']) ?? asString(json['id']) ?? '',
      name: asString(json['name']) ?? 'Room',
      maxOccupancy: asInt(json['maxOccupancy']) ?? 2,
      ratePlans: plans is List ? plans.map(AvailableRatePlan.fromJson).toList() : const [],
    );
  }
}

class Availability {
  const Availability({required this.rooms, required this.currency});

  final List<AvailableRoom> rooms;
  final String currency;

  factory Availability.fromJson(dynamic raw) {
    final json = asMap(raw);
    final rooms = json['rooms'];
    final property = asMap(json['property']);
    return Availability(
      rooms: rooms is List ? rooms.map(AvailableRoom.fromJson).toList() : const [],
      currency: asString(property['currency']) ?? 'INR',
    );
  }
}

class GuestProfile {
  const GuestProfile({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
  });

  final String id;
  final String email;
  final String name;
  final String? phone;

  factory GuestProfile.fromJson(dynamic raw) {
    final json = asMap(raw);
    return GuestProfile(
      id: asString(json['id']) ?? '',
      email: asString(json['email']) ?? '',
      name: asString(json['name']) ?? '',
      phone: asString(json['phone']),
    );
  }
}

class AuthSession {
  const AuthSession({required this.accessToken, required this.guest});

  final String accessToken;
  final GuestProfile guest;

  factory AuthSession.fromJson(dynamic raw) {
    final json = asMap(raw);
    return AuthSession(
      accessToken: asString(json['accessToken']) ?? '',
      guest: GuestProfile.fromJson(json['guest']),
    );
  }
}

class PropertySnippet {
  const PropertySnippet({
    required this.name,
    required this.slug,
    required this.city,
    required this.currency,
  });

  final String name;
  final String slug;
  final String? city;
  final String currency;

  factory PropertySnippet.fromJson(dynamic raw) {
    final json = asMap(raw);
    return PropertySnippet(
      name: asString(json['name']) ?? 'Stay',
      slug: asString(json['slug']) ?? '',
      city: asString(json['city']),
      currency: asString(json['currency']) ?? 'INR',
    );
  }
}

class GuestBookingSummary {
  const GuestBookingSummary({
    required this.id,
    required this.reference,
    required this.status,
    required this.checkIn,
    required this.checkOut,
    required this.totalMinor,
    required this.roomType,
    required this.property,
    required this.cancellable,
  });

  final String id;
  final String reference;
  final String status;
  final String checkIn;
  final String checkOut;
  final int totalMinor;
  final String roomType;
  final PropertySnippet property;
  final bool cancellable;

  factory GuestBookingSummary.fromJson(dynamic raw) {
    final json = asMap(raw);
    return GuestBookingSummary(
      id: asString(json['id']) ?? '',
      reference: asString(json['reference']) ?? '',
      status: asString(json['status']) ?? '',
      checkIn: asString(json['checkIn']) ?? '',
      checkOut: asString(json['checkOut']) ?? '',
      totalMinor: asInt(json['totalMinor']) ?? 0,
      roomType: asString(json['roomType']) ?? '',
      property: PropertySnippet.fromJson(json['property']),
      cancellable: json['cancellable'] == true,
    );
  }
}

class GuestBookings {
  const GuestBookings({required this.upcoming, required this.past});

  final List<GuestBookingSummary> upcoming;
  final List<GuestBookingSummary> past;

  factory GuestBookings.fromJson(dynamic raw) {
    final json = asMap(raw);
    List<GuestBookingSummary> read(dynamic value) {
      if (value is! List) return const [];
      return value.map(GuestBookingSummary.fromJson).toList();
    }

    return GuestBookings(upcoming: read(json['upcoming']), past: read(json['past']));
  }
}

class BookingView {
  const BookingView({
    required this.id,
    required this.reference,
    required this.status,
    required this.roomType,
    required this.checkIn,
    required this.checkOut,
    required this.totalMinor,
    required this.guestName,
    required this.cancellable,
    required this.property,
  });

  final String id;
  final String reference;
  final String status;
  final String roomType;
  final String checkIn;
  final String checkOut;
  final int totalMinor;
  final String guestName;
  final bool cancellable;
  final PropertySnippet? property;

  factory BookingView.fromJson(dynamic raw) {
    final json = asMap(raw);
    return BookingView(
      id: asString(json['id']) ?? '',
      reference: asString(json['reference']) ?? '',
      status: asString(json['status']) ?? '',
      roomType: asString(json['roomType']) ?? '',
      checkIn: asString(json['checkIn']) ?? '',
      checkOut: asString(json['checkOut']) ?? '',
      totalMinor: asInt(json['totalMinor']) ?? 0,
      guestName: asString(json['guestName']) ?? '',
      cancellable: json['cancellable'] == true,
      property: json['property'] == null ? null : PropertySnippet.fromJson(json['property']),
    );
  }
}

class HoldResult {
  const HoldResult({
    required this.bookingId,
    required this.reference,
    required this.totalMinor,
    required this.holdExpiresAt,
  });

  final String bookingId;
  final String reference;
  final int totalMinor;
  final String holdExpiresAt;

  factory HoldResult.fromJson(dynamic raw) {
    final json = asMap(raw);
    return HoldResult(
      bookingId: asString(json['bookingId']) ?? asString(json['id']) ?? '',
      reference: asString(json['reference']) ?? '',
      totalMinor: asInt(json['totalMinor']) ?? 0,
      holdExpiresAt: asString(json['holdExpiresAt']) ?? '',
    );
  }
}

Map<String, dynamic> asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

String? asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int? asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

List<String> photoList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((item) {
        if (item is String) return item;
        if (item is Map && item['url'] != null) return item['url'].toString();
        return '';
      })
      .where((item) => item.isNotEmpty)
      .toList();
}

String? mediaUrl(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
  final origin = bookingApiBase().replaceFirst(RegExp(r'/api$'), '');
  if (raw.startsWith('/')) return '$origin$raw';
  return '$origin/$raw';
}

String formatPrice(int? minor, [String currency = 'INR']) {
  if (minor == null) return 'Price on request';
  final amount = (minor / 100).round();
  final negative = amount < 0;
  final digits = amount.abs().toString();
  final grouped = _groupIndian(digits);
  final symbol = currency == 'INR' ? '₹' : '$currency ';
  return '$symbol${negative ? '-' : ''}$grouped';
}

String _groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last3';
}

Future<ApiResult<MarketplaceCatalog>> listProperties({String? city, int page = 1}) async {
  final uri = Uri.parse('${bookingApiBase()}/public/properties').replace(
    queryParameters: {
      'limit': '12',
      'page': '$page',
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    },
  );
  final data = await _get(uri, MarketplaceCatalog.fromJson);
  if (data == null) return const ApiResult.offline();
  return ApiResult.ok(data);
}

Future<PropertyDetail?> getPropertyDetail(String slug) {
  return _get(Uri.parse('${bookingApiBase()}/public/$slug/property'), PropertyDetail.fromJson);
}

Future<Availability?> getAvailability(
  String slug,
  String checkIn,
  String checkOut, {
  int adults = 2,
  int children = 0,
}) {
  final uri = Uri.parse('${bookingApiBase()}/public/$slug/availability').replace(
    queryParameters: {
      'checkIn': checkIn,
      'checkOut': checkOut,
      'adults': '$adults',
      'children': '$children',
    },
  );
  return _get(uri, Availability.fromJson);
}

Future<HoldResult> createHold(String slug, Map<String, dynamic> payload, {String? token}) {
  return _send(
    Uri.parse('${bookingApiBase()}/public/$slug/hold'),
    'POST',
    payload,
    HoldResult.fromJson,
    token: token,
  );
}

Future<BookingView?> getBooking(String slug, String bookingId) {
  return _get(Uri.parse('${bookingApiBase()}/public/$slug/booking/$bookingId'), BookingView.fromJson);
}

class PayOrderSession {
  const PayOrderSession({required this.mock, required this.alreadyConfirmed, this.orderId, this.keyId});

  final bool mock;
  final bool alreadyConfirmed;
  final String? orderId;
  final String? keyId;

  factory PayOrderSession.fromJson(dynamic raw) {
    final json = asMap(raw);
    return PayOrderSession(
      mock: json['mock'] == true,
      alreadyConfirmed: json['alreadyConfirmed'] == true,
      orderId: asString(json['orderId']),
      keyId: asString(json['keyId']),
    );
  }
}

Future<PayOrderSession> createPayOrder(String slug, String bookingId) {
  return _send(
    Uri.parse('${bookingApiBase()}/public/$slug/pay/order'),
    'POST',
    {'bookingId': bookingId},
    PayOrderSession.fromJson,
  );
}

Future<void> verifyPayOrder(
  String slug, {
  required String bookingId,
  required String razorpayOrderId,
  required String razorpayPaymentId,
  required String razorpaySignature,
}) {
  return _send(
    Uri.parse('${bookingApiBase()}/public/$slug/pay/verify'),
    'POST',
    {
      'bookingId': bookingId,
      'razorpayOrderId': razorpayOrderId,
      'razorpayPaymentId': razorpayPaymentId,
      'razorpaySignature': razorpaySignature,
    },
    (_) {},
  );
}

Future<List<Map<String, dynamic>>> getPublicRecords(String path) async {
  try {
    return await _get(Uri.parse('${bookingApiBase()}$path'), (dynamic value) {
          if (value is! List) return const <Map<String, dynamic>>[];
          return value.map(asMap).where((item) => item.isNotEmpty).toList();
        }) ??
        const [];
  } on ApiException {
    return const [];
  }
}

Future<void> confirmBooking(String slug, String bookingId) {
  return _send(
    Uri.parse('${bookingApiBase()}/public/$slug/confirm'),
    'POST',
    {'bookingId': bookingId},
    (data) => data,
  );
}

Future<AuthSession> guestLogin({required String email, required String password}) {
  return _send(
    Uri.parse('${bookingApiBase()}/guest/auth/login'),
    'POST',
    {'email': email, 'password': password},
    AuthSession.fromJson,
  );
}

Future<AuthSession> guestRegister({
  required String name,
  required String email,
  required String password,
  String? phone,
}) {
  return _send(
    Uri.parse('${bookingApiBase()}/guest/auth/register'),
    'POST',
    {
      'name': name,
      'email': email,
      'password': password,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    },
    AuthSession.fromJson,
  );
}

class HolidayPackage {
  const HolidayPackage({
    required this.id,
    required this.slug,
    required this.title,
    required this.destination,
    required this.days,
    required this.nights,
    required this.pricePerPersonMinor,
    required this.currency,
    required this.description,
    required this.inclusions,
    required this.photos,
    required this.badge,
  });

  final String id;
  final String slug;
  final String title;
  final String destination;
  final int days;
  final int nights;
  final int pricePerPersonMinor;
  final String currency;
  final String? description;
  final List<String> inclusions;
  final List<String> photos;
  final String? badge;

  factory HolidayPackage.fromJson(dynamic raw) {
    final json = asMap(raw);
    final inclusions = json['inclusions'];
    return HolidayPackage(
      id: asString(json['id']) ?? '',
      slug: asString(json['slug']) ?? '',
      title: asString(json['title']) ?? asString(json['name']) ?? 'Package',
      destination: asString(json['destination']) ?? '',
      days: asInt(json['days']) ?? 0,
      nights: asInt(json['nights']) ?? 0,
      pricePerPersonMinor: asInt(json['pricePerPersonMinor']) ?? 0,
      currency: asString(json['currency']) ?? 'INR',
      description: asString(json['description']),
      inclusions: inclusions is List ? inclusions.map((item) => item.toString()).where((item) => item.isNotEmpty).toList() : const [],
      photos: photoList(json['photos']),
      badge: asString(json['badge']),
    );
  }
}

class HolidayCatalog {
  const HolidayCatalog({required this.total, required this.packages});

  final int total;
  final List<HolidayPackage> packages;

  factory HolidayCatalog.fromJson(dynamic raw) {
    final json = asMap(raw);
    final rows = json['packages'];
    return HolidayCatalog(
      total: asInt(json['total']) ?? (rows is List ? rows.length : 0),
      packages: rows is List ? rows.map(HolidayPackage.fromJson).toList() : const [],
    );
  }
}

class PackageEnquiry {
  const PackageEnquiry({required this.reference});

  final String reference;

  factory PackageEnquiry.fromJson(dynamic raw) {
    final json = asMap(raw);
    return PackageEnquiry(reference: asString(json['reference']) ?? '');
  }
}

Future<ApiResult<HolidayCatalog>> listHolidayPackages({String? destination, int page = 1, int limit = 12}) async {
  final uri = Uri.parse('${bookingApiBase()}/public/marketplace-packages').replace(
    queryParameters: {
      'limit': '$limit',
      'page': '$page',
      'sort': 'popular',
      if (destination != null && destination.trim().isNotEmpty) 'destination': destination.trim(),
    },
  );
  final data = await _get(uri, HolidayCatalog.fromJson);
  if (data == null) return const ApiResult.offline();
  return ApiResult.ok(data);
}

Future<HolidayPackage?> getHolidayPackage(String slug) {
  return _get(Uri.parse('${bookingApiBase()}/public/marketplace-packages/$slug'), HolidayPackage.fromJson);
}

Future<PackageEnquiry> enquireHolidayPackage(
  String slug, {
  required String name,
  required String email,
  required String phone,
  String? message,
}) {
  return _send(
    Uri.parse('${bookingApiBase()}/public/marketplace-packages/$slug/enquire'),
    'POST',
    {
      'name': name,
      'email': email,
      'phone': phone,
      if (message != null && message.isNotEmpty) 'message': message,
    },
    PackageEnquiry.fromJson,
  );
}

Future<GuestProfile?> getGuestMe(String token) {
  return _get(Uri.parse('${bookingApiBase()}/guest/me'), GuestProfile.fromJson, token: token);
}

Future<GuestProfile> updateGuestMe(String token, {String? name, String? phone}) {
  return _send(
    Uri.parse('${bookingApiBase()}/guest/me'),
    'PATCH',
    {
      'name': ?name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    },
    GuestProfile.fromJson,
    token: token,
  );
}

Future<GuestBookings?> getGuestBookings(String token) {
  return _get(Uri.parse('${bookingApiBase()}/guest/bookings'), GuestBookings.fromJson, token: token);
}

Future<BookingView?> getGuestBooking(String token, String bookingId) {
  return _get(Uri.parse('${bookingApiBase()}/guest/bookings/$bookingId'), BookingView.fromJson, token: token);
}

Future<void> cancelGuestBooking(String token, String bookingId, {String? reason}) {
  return _send(
    Uri.parse('${bookingApiBase()}/guest/bookings/$bookingId/cancel'),
    'POST',
    {'reason': ?reason},
    (data) => data,
    token: token,
  );
}

Future<T?> _get<T>(Uri uri, T Function(dynamic data) parse, {String? token}) async {
  try {
    final response = await http.get(uri, headers: _headers(token));
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    final body = jsonDecode(response.body);
    if (body is! Map || !body.containsKey('data')) return null;
    return parse(body['data']);
  } catch (_) {
    return null;
  }
}

Future<T> _send<T>(
  Uri uri,
  String method,
  Map<String, dynamic> payload,
  T Function(dynamic data) parse, {
  String? token,
}) async {
  final headers = {..._headers(token), 'Content-Type': 'application/json'};
  final body = jsonEncode(payload);
  final http.Response response;
  try {
    response = method == 'PATCH'
        ? await http.patch(uri, headers: headers, body: body)
        : await http.post(uri, headers: headers, body: body);
  } catch (_) {
    throw ApiException('Booking API looks offline. Start it on port 4000.');
  }

  dynamic decoded;
  try {
    decoded = jsonDecode(response.body);
  } catch (_) {
    decoded = null;
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    final message = decoded is Map ? decoded['message'] : null;
    if (message is List) throw ApiException(message.join(', '));
    throw ApiException(message?.toString() ?? 'Request failed (${response.statusCode})');
  }
  if (decoded is! Map || !decoded.containsKey('data')) {
    throw ApiException('Unexpected API response');
  }
  return parse(decoded['data']);
}

Map<String, String> _headers(String? token) {
  return {if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token'};
}
