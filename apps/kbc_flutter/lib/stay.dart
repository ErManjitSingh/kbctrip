class StayQuery {
  const StayQuery({
    this.city,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
  });

  final String? city;
  final String checkIn;
  final String checkOut;
  final int adults;
  final int children;

  Map<String, String> toQuery() {
    return {
      if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
      'checkIn': checkIn,
      'checkOut': checkOut,
      'adults': '$adults',
      'children': '$children',
    };
  }
}

final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

String isoDaysFromNow(int days) {
  final now = DateTime.now().toUtc();
  final midnight = DateTime.utc(now.year, now.month, now.day).add(Duration(days: days));
  return midnight.toIso8601String().substring(0, 10);
}

StayQuery defaultStay() {
  return StayQuery(
    checkIn: isoDaysFromNow(7),
    checkOut: isoDaysFromNow(9),
    adults: 2,
    children: 0,
  );
}

int _clamp(String? raw, int min, int max, int fallback) {
  final value = int.tryParse(raw ?? '');
  if (value == null) return fallback;
  if (value < min) return min;
  if (value > max) return max;
  return value;
}

StayQuery parseStay(Map<String, String> params) {
  final defaults = defaultStay();
  final checkIn = _isoDate.hasMatch(params['checkIn'] ?? '') ? params['checkIn']! : defaults.checkIn;
  var checkOut = _isoDate.hasMatch(params['checkOut'] ?? '') ? params['checkOut']! : defaults.checkOut;
  if (checkOut.compareTo(checkIn) <= 0) {
    final next = DateTime.parse('${checkIn}T00:00:00Z').add(const Duration(days: 2));
    checkOut = next.toIso8601String().substring(0, 10);
  }
  final city = params['city']?.trim();
  return StayQuery(
    city: city == null || city.isEmpty ? null : city,
    checkIn: checkIn,
    checkOut: checkOut,
    adults: _clamp(params['adults'], 1, 10, defaults.adults),
    children: _clamp(params['children'], 0, 10, 0),
  );
}

int stayNights(StayQuery stay) {
  final start = DateTime.parse('${stay.checkIn}T00:00:00Z');
  final end = DateTime.parse('${stay.checkOut}T00:00:00Z');
  final nights = end.difference(start).inDays;
  return nights < 1 ? 1 : nights;
}

String formatStayDay(String iso) {
  final date = DateTime.tryParse('${iso}T00:00:00Z')?.toUtc();
  if (date == null) return iso;
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${date.day} ${months[date.month - 1]}';
}

String guestLabel(StayQuery stay) {
  final count = stay.adults + stay.children;
  return '$count guest${count == 1 ? '' : 's'}';
}

String stayPath(String path, StayQuery stay, [Map<String, String> extra = const {}]) {
  return Uri(path: path, queryParameters: {...stay.toQuery(), ...extra}).toString();
}
