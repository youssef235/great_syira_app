import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ride_history_model.dart';

class RideHistoryCard extends StatelessWidget {
  final Ride ride;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const RideHistoryCard({
    Key? key,
    required this.ride,
    this.onTap,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateTime.parse(ride.createdAt);
    final formattedDate = DateFormat('yyyy-MM-dd').format(date.toLocal());
    final time = DateFormat('HH:mm').format(date.toLocal());

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('طلب رقم: ${ride.id}', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('$formattedDate - $time', style: TextStyle(color: Colors.grey)),
                ],
              ),
              SizedBox(height: 12),
              Text('العميل: ${ride.clientName}'),
              Text('المزود: ${ride.providerName}'),
              Text('الخدمة: ${ride.serviceName}'),
              Text('السعر: ${ride.totalPrice.toStringAsFixed(2)} ج'),

              if (onCancel != null) ...[
                SizedBox(height: 12),
                ElevatedButton(
                  onPressed: onCancel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('إلغاء الرحلة', style: TextStyle(color: Colors.white)),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
