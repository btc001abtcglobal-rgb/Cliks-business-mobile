class EWayBill {
  final String billNo;
  final String transporter;
  final String vehicleNumber;
  final double distance;
  final String dispatchLoc;
  final String deliveryDest;
  final DateTime date;
  final String status;

  EWayBill({
    required this.billNo,
    required this.transporter,
    required this.vehicleNumber,
    required this.distance,
    required this.dispatchLoc,
    required this.deliveryDest,
    required this.date,
    required this.status,
  });

  factory EWayBill.fromJson(Map<String, dynamic> json) {
    return EWayBill(
      billNo: json['eway_bill_number']?.toString() ?? json['billNo']?.toString() ?? '',
      transporter: json['transporter_name']?.toString() ?? json['transporter']?.toString() ?? '',
      vehicleNumber: json['vehicle_number']?.toString() ?? json['vehicleNumber']?.toString() ?? '',
      distance: double.tryParse(json['transport_distance']?.toString() ?? '') ?? 
                (json['distance'] as num?)?.toDouble() ?? 0.0,
      dispatchLoc: json['dispatch_location']?.toString() ?? json['dispatchLoc']?.toString() ?? '',
      deliveryDest: json['delivery_location']?.toString() ?? json['deliveryDest']?.toString() ?? '',
      date: json['created_at'] != null 
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : (json['date'] != null ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now()) : DateTime.now()),
      status: json['status']?.toString() ?? json['status']?.toString() ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'billNo': billNo,
      'transporter': transporter,
      'vehicleNumber': vehicleNumber,
      'distance': distance,
      'dispatchLoc': dispatchLoc,
      'deliveryDest': deliveryDest,
      'date': date.toIso8601String(),
      'status': status,
    };
  }
}
