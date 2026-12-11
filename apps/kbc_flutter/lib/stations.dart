class TrainStation {
  const TrainStation({required this.code, required this.name, required this.city});

  final String code;
  final String name;
  final String city;
}

const trainStations = <TrainStation>[
  TrainStation(code: 'NDLS', name: 'New Delhi', city: 'Delhi'),
  TrainStation(code: 'NZM', name: 'Hazrat Nizamuddin', city: 'Delhi'),
  TrainStation(code: 'BCT', name: 'Mumbai Central', city: 'Mumbai'),
  TrainStation(code: 'CSMT', name: 'Chhatrapati Shivaji Maharaj T', city: 'Mumbai'),
  TrainStation(code: 'HWH', name: 'Howrah Junction', city: 'Kolkata'),
  TrainStation(code: 'SDAH', name: 'Sealdah', city: 'Kolkata'),
  TrainStation(code: 'MAS', name: 'Chennai Central', city: 'Chennai'),
  TrainStation(code: 'SBC', name: 'KSR Bengaluru', city: 'Bengaluru'),
  TrainStation(code: 'YPR', name: 'Yesvantpur Jn', city: 'Bengaluru'),
  TrainStation(code: 'PUNE', name: 'Pune Junction', city: 'Pune'),
  TrainStation(code: 'ADI', name: 'Ahmedabad Jn', city: 'Ahmedabad'),
  TrainStation(code: 'JP', name: 'Jaipur Junction', city: 'Jaipur'),
  TrainStation(code: 'LKO', name: 'Lucknow Charbagh', city: 'Lucknow'),
  TrainStation(code: 'HYB', name: 'Hyderabad Deccan', city: 'Hyderabad'),
  TrainStation(code: 'SC', name: 'Secunderabad Jn', city: 'Hyderabad'),
  TrainStation(code: 'CNB', name: 'Kanpur Central', city: 'Kanpur'),
  TrainStation(code: 'PNBE', name: 'Patna Junction', city: 'Patna'),
  TrainStation(code: 'BPL', name: 'Bhopal Junction', city: 'Bhopal'),
  TrainStation(code: 'CDG', name: 'Chandigarh', city: 'Chandigarh'),
  TrainStation(code: 'JAT', name: 'Jammu Tawi', city: 'Jammu'),
  TrainStation(code: 'BSB', name: 'Varanasi Jn', city: 'Varanasi'),
  TrainStation(code: 'GKP', name: 'Gorakhpur Jn', city: 'Gorakhpur'),
  TrainStation(code: 'UDZ', name: 'Udaipur City', city: 'Udaipur'),
];

List<TrainStation> filterStations(String query, {String? exclude}) {
  final q = query.trim().toLowerCase();
  return trainStations.where((station) {
    if (exclude != null && station.code == exclude) return false;
    if (q.isEmpty) return true;
    return station.code.toLowerCase().contains(q) ||
        station.name.toLowerCase().contains(q) ||
        station.city.toLowerCase().contains(q);
  }).take(8).toList();
}
