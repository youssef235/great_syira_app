import 'package:flutter/material.dart';
import '../models/ProviderModel.dart';

class ProviderCard extends StatelessWidget {
  final ProviderModel provider;

  const ProviderCard({Key? key, required this.provider}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(provider.imageUrl ?? ''),
        ),
        title: Text(provider.name),
        subtitle: Text('الخدمة: ${provider.serviceName}'),
        trailing: Text('${provider.distance.toStringAsFixed(1)} كم'),
      ),
    );
  }
}
