// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../cubit/Service/ServiceCubit.dart';
// import '../cubit/Service/ServiceState.dart';
// import '../cubit/service_request/service_ride_cubit.dart';
// import '../models/ProviderModel.dart';
// import '../widgets/ProviderCard.dart';
//
//
// class AllNearbyProvidersScreen extends StatefulWidget {
//   final double latitude;
//   final double longitude;
//
//   const AllNearbyProvidersScreen({
//     Key? key,
//     required this.latitude,
//     required this.longitude,
//   }) : super(key: key);
//
//   @override
//   State<AllNearbyProvidersScreen> createState() => _AllNearbyProvidersScreenState();
// }
//
// class _AllNearbyProvidersScreenState extends State<AllNearbyProvidersScreen> {
//   late ServiceRequestCubit _cubit;
//   String _searchText = '';
//   int? _selectedServiceId;
//
//   @override
//   void initState() {
//     super.initState();
//     _cubit = context.read<ServiceRequestCubit>();
//     _cubit.fetchAllNearbyProviders(widget.latitude, widget.longitude); // ← يجب تعديل cubit
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("مقدمو الخدمة القريبون"),
//       ),
//       body: BlocBuilder<ServiceRequestCubit, ServiceRequestState>(
//         builder: (context, state) {
//           if (state is ServiceRequestLoading) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (state is ServiceRequestLoaded) {
//             final providers = state.providers
//                 .where((p) => _searchText.isEmpty || p.name.toLowerCase().contains(_searchText.toLowerCase()))
//                 .where((p) => _selectedServiceId == null || p.serviceId == _selectedServiceId)
//                 .toList();
//
//             final services = _extractServices(state.providers);
//
//             return Column(
//               children: [
//                 _buildSearchBar(),
//                 _buildServiceFilterChips(services),
//                 const Divider(),
//                 Expanded(
//                   child: ListView.builder(
//                     itemCount: providers.length,
//                     itemBuilder: (_, index) {
//                       return ProviderCard(provider: providers[index]);
//                     },
//                   ),
//                 ),
//               ],
//             );
//           } else if (state is ServiceRequestError) {
//             return Center(child: Text(state.message));
//           }
//           return const SizedBox();
//         },
//       ),
//     );
//   }
//
//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: TextField(
//         decoration: InputDecoration(
//           hintText: 'ابحث عن مزود...',
//           prefixIcon: const Icon(Icons.search),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//         onChanged: (val) {
//           setState(() => _searchText = val);
//         },
//       ),
//     );
//   }
//
//   Widget _buildServiceFilterChips(List<Map<String, dynamic>> services) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       child: Row(
//         children: [
//           ChoiceChip(
//             label: const Text('الكل'),
//             selected: _selectedServiceId == null,
//             onSelected: (_) => setState(() => _selectedServiceId = null),
//           ),
//           const SizedBox(width: 8),
//           ...services.map((s) {
//             return Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 4),
//               child: ChoiceChip(
//                 label: Text(s['name']),
//                 selected: _selectedServiceId == s['id'],
//                 onSelected: (_) => setState(() => _selectedServiceId = s['id']),
//               ),
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }
//
//   List<Map<String, dynamic>> _extractServices(List<ProviderModel> providers) {
//     final uniqueServices = <int, String>{};
//     for (var p in providers) {
//       uniqueServices[p.serviceId] = p.serviceName ?? 'غير معروف';
//     }
//     return uniqueServices.entries.map((e) => {'id': e.key, 'name': e.value}).toList();
//   }
// }
