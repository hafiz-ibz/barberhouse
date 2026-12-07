class User {
  final int id;
  final String name, email, role;
  final String? phone;
  User({required this.id, required this.name, required this.email, required this.role, this.phone});
  factory User.fromJson(Map<String, dynamic> j) =>
      User(id: j['id'], name: j['name'], email: j['email'], role: j['role'], phone: j['phone']);
  bool get isAdmin => role == 'admin';
}

class ServiceItem {
  final int id, price, duration;
  final String name;
  final String? description, includes;

  ServiceItem({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    this.description,
    this.includes,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> j) {
    return ServiceItem(
      id: (j['id'] as num).toInt(),
      name: j['name']?.toString() ?? '',
      price: (j['price'] as num).toInt(),
      duration: (j['duration_minutes'] as num).toInt(),
      description: j['description']?.toString(),
      includes: j['includes']?.toString(),
    );
  }

  List<String> get includeList =>
      (includes ?? '')
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
}

class Booking {
  final int id, serviceId;
  final String serviceName, date, time, status;
  final int servicePrice;
  final String? notes, imageUrl, customerName;
  Booking({required this.id, required this.serviceId, required this.serviceName, required this.servicePrice,
      required this.date, required this.time, required this.status, this.notes, this.imageUrl, this.customerName});
  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'], serviceId: j['service_id'], serviceName: j['service_name'],
        servicePrice: j['service_price'], date: j['booking_date'],
        time: (j['booking_time'] as String).substring(0, 5), status: j['status'],
        notes: j['notes'], imageUrl: j['image_url'], customerName: j['customer_name']);
}
