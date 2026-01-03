class AttendanceModel {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime? checkin;
  final DateTime? checkout;
  final String status;
  final String? wifiSsid;
  final String? wifiBssid;
  final bool? approved;
  final DateTime createdAt;

  AttendanceModel({
    required this.id,
    required this.employeeId,
    required this.date,
    this.checkin,
    this.checkout,
    required this.status,
    this.wifiSsid,
    this.wifiBssid,
    this.approved,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    try {
      // Helper to safely parse dates
      DateTime? parseDate(dynamic value) {
        if (value == null) return null;
        if (value is DateTime) return value;
        if (value is String && value.isNotEmpty) {
          try {
            return DateTime.parse(value);
          } catch (_) {
            return null;
          }
        }
        return null;
      }

      final dateStr = json['date'] ?? json['createdAt'] ?? json['createdat'];
      DateTime parsedDate = DateTime.now();
      if (dateStr != null) {
        final parsed = parseDate(dateStr);
        if (parsed != null) parsedDate = parsed;
      }

      return AttendanceModel(
        id: (json['id'] ?? '').toString(),
        employeeId: (json['employeeId'] ?? json['employeeid'] ?? '').toString(),
        date: parsedDate,
        checkin: parseDate(json['checkin']),
        checkout: parseDate(json['checkout']),
        status: (json['status'] ?? 'unknown').toString(),
        wifiSsid: json['wifiSsid']?.toString() ?? json['wifissid']?.toString(),
        wifiBssid:
            json['wifiBssid']?.toString() ?? json['wifibssid']?.toString(),
        approved: json['approved'] != null
            ? (json['approved'].toString().toLowerCase() == 'true' ||
                  json['approved'] == 1)
            : false,
        createdAt:
            parseDate(json['createdAt'] ?? json['createdat']) ?? DateTime.now(),
      );
    } catch (e) {
      // Fallback untuk parsing error
      return AttendanceModel(
        id: json['id']?.toString() ?? '',
        employeeId:
            (json['employeeId'] ?? json['employeeid'])?.toString() ?? '',
        date: DateTime.now(),
        status: json['status']?.toString() ?? 'unknown',
      );
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'employeeId': employeeId,
    'date': date.toIso8601String(),
    'checkin': checkin?.toIso8601String(),
    'checkout': checkout?.toIso8601String(),
    'status': status,
    'wifiSsid': wifiSsid,
    'wifiBssid': wifiBssid,
    'approved': approved,
    'createdAt': createdAt.toIso8601String(),
  };
}
