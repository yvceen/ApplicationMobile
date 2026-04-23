class TransportItem {
  const TransportItem({
    required this.studentName,
    required this.classroomName,
    required this.assignmentActive,
    required this.period,
    required this.pickupPoint,
    required this.routeName,
    required this.startPoint,
    required this.endPoint,
    required this.pickupTime,
    required this.dropTime,
    required this.vehicleName,
    required this.registrationNumber,
    required this.driverName,
    required this.driverPhone,
    required this.stops,
  });

  final String studentName;
  final String classroomName;
  final bool assignmentActive;
  final String period;
  final String pickupPoint;
  final String routeName;
  final String startPoint;
  final String endPoint;
  final String pickupTime;
  final String dropTime;
  final String vehicleName;
  final String registrationNumber;
  final String driverName;
  final String driverPhone;
  final List<TransportStop> stops;

  factory TransportItem.fromJson(Map<String, dynamic> json) {
    final studentJson = json['student'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final assignmentJson = json['assignment'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final routeJson = json['route'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final vehicleJson = json['vehicle'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final stopsJson = routeJson['stops'] as List<dynamic>? ?? const <dynamic>[];

    return TransportItem(
      studentName: (studentJson['name'] as String?) ?? '',
      classroomName: (studentJson['classroom'] as String?) ?? '',
      assignmentActive: assignmentJson['is_active'] as bool? ?? false,
      period: (assignmentJson['period'] as String?) ?? '',
      pickupPoint: (assignmentJson['pickup_point'] as String?) ?? '',
      routeName: (routeJson['name'] as String?) ?? '',
      startPoint: (routeJson['start_point'] as String?) ?? '',
      endPoint: (routeJson['end_point'] as String?) ?? '',
      pickupTime: (routeJson['pickup_time'] as String?) ?? '',
      dropTime: (routeJson['drop_time'] as String?) ?? '',
      vehicleName: (vehicleJson['name'] as String?) ?? '',
      registrationNumber: (vehicleJson['registration_number'] as String?) ?? '',
      driverName: (vehicleJson['driver_name'] as String?) ?? '',
      driverPhone: (vehicleJson['driver_phone'] as String?) ?? '',
      stops: stopsJson.whereType<Map<String, dynamic>>().map(TransportStop.fromJson).toList(),
    );
  }
}

class TransportStop {
  const TransportStop({
    required this.name,
    required this.scheduledTime,
    required this.order,
  });

  final String name;
  final String scheduledTime;
  final int order;

  factory TransportStop.fromJson(Map<String, dynamic> json) {
    return TransportStop(
      name: (json['name'] as String?) ?? '',
      scheduledTime: (json['scheduled_time'] as String?) ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }
}
