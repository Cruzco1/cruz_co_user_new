import 'package:get/get.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/order_detail/controller/order_list_controller.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../utils/Widgets/primary_app_bar.dart';
import '../../utils/home_app_bar.dart';
import 'widgets/order_widget.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // Controller ko Get.find() use karein taake same instance mile
  OrderListController get orderListController {
    if (Get.isRegistered<OrderListController>()) {
      return Get.find<OrderListController>();
    } else {
      return Get.put(OrderListController());
    }
  }

  @override
  void initState() {
    super.initState();

    // Sirf pehli baar API call karein
    Future.microtask(() {
      if (mounted) {
        // Check karein ke data already loaded hai ya nahi
        if (orderListController.foodOrdersList.isEmpty &&
            orderListController.foodCompletedOrdersList.isEmpty &&
            !orderListController.hasDataLoaded) {
          orderListController.firstLoadOrderList();
        }
      }
    });

    // ScrollController setup sirf agar already nahi hai
    if (orderListController.scrollController == null) {
      orderListController.scrollController = ScrollController()
        ..addListener(orderListController.loadMoreOrderList);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: Stack(
        children: [
          Obx(() {
            return orderListController.isLoading.isTrue
                ? customLoader(AppColors.PRIMARY_COLOR)
                : Column(
                    children: [
                      // SizedBox(height: 1),
                      PrimaryAppBarHome(
                        isPrefix: false,
                        appBarColor: AppColors.WHITE_COLOR,
                      ),
                      // PrimaryAppBarr(
                      //   isPrefix: false,
                      //   prefixColor: AppColors.BLACK,
                      //   centerText: "my_orders".tr,
                      //   middleFontSize: AppDimensions.FONT_SIZE_20,
                      //   middlefontColor: AppColors.WHITE_COLOR,
                      //   appBarColor: AppColors.PRIMARY_COLOR,
                      // ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () =>
                              orderListController.firstLoadOrderList(),
                          child: orderListController.foodOrdersList.isEmpty &&
                                  orderListController
                                      .foodCompletedOrdersList.isEmpty
                              ? SingleChildScrollView(
                                  physics: AlwaysScrollableScrollPhysics(),
                                  child: Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.6,
                                    child: Center(
                                      child: Image.asset(
                                          'assets/empty_order.png',
                                          scale: 1),
                                    ),
                                  ),
                                )
                              : FoodOrdersScreen(
                                  orderListController: orderListController,
                                  foodOrdersCompleted: orderListController
                                      .foodCompletedOrdersList,
                                  controller:
                                      orderListController.scrollController!,
                                  foodOrders:
                                      orderListController.foodOrdersList),
                        ),
                      ),
                    ],
                  );
          }),
          Obx(() {
            return orderListController.isLoadMoreRunning.isTrue
                ? Padding(
                    padding: AppPaddings.defaultPadding,
                    child: customLoader(AppColors.PRIMARY_COLOR),
                  )
                : const SizedBox.shrink();
          })
        ],
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:truck_dropp/Utils/Loader/app_loader.dart';
// import 'package:truck_dropp/app_modules/order_detail/controller/order_list_controller.dart';
// import 'package:truck_dropp/utils/app_imports/app_imports.dart';
// import '../../data/data_sources/remote/api_manager.dart';
// import '../../utils/Widgets/primary_app_bar.dart';
// import 'model/food_order_list.dart';

// class TrackPackageScreen extends StatefulWidget {
//   const TrackPackageScreen({Key? key}) : super(key: key);

//   @override
//   State<TrackPackageScreen> createState() => _TrackPackageScreenState();
// }

// class _TrackPackageScreenState extends State<TrackPackageScreen> {
//   final TextEditingController searchController = TextEditingController();

//   OrderListController get orderListController {
//     if (Get.isRegistered<OrderListController>()) {
//       return Get.find<OrderListController>();
//     } else {
//       return Get.put(OrderListController());
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     // Load initial data
//     Future.microtask(() {
//       if (mounted) {
//         orderListController.firstLoadOrderList(loading: true);
//       }
//     });
//   }

//   void searchOrder() {
//     String searchQuery = searchController.text.trim();
//     if (searchQuery.isNotEmpty) {
//       // Call the API with search parameter
//       orderListController.searchOrderByNumber(searchQuery);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: AppColors.WHITE_COLOR,
//         body: Column(
//           children: [
//             // Header Section with gradient
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     Color(0xFF6C63FF),
//                     Color(0xFF9C88FF),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.only(
//                   bottomLeft: Radius.circular(24),
//                   bottomRight: Radius.circular(24),
//                 ),
//               ),
//               padding: EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(height: 20),
//                   Text(
//                     "Track your package",
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     "Please enter your tracking number",
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.white.withOpacity(0.8),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   // Search Field
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 10,
//                           offset: Offset(0, 5),
//                         ),
//                       ],
//                     ),
//                     child: TextField(
//                       controller: searchController,
//                       decoration: InputDecoration(
//                         hintText: "Tracking number",
//                         hintStyle: TextStyle(color: Colors.grey[500]),
//                         prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
//                         suffixIcon: GestureDetector(
//                           onTap: searchOrder,
//                           child: Container(
//                             margin: EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: Color(0xFF6C63FF),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               Icons.arrow_forward,
//                               color: Colors.white,
//                               size: 20,
//                             ),
//                           ),
//                         ),
//                         border: InputBorder.none,
//                         contentPadding: EdgeInsets.symmetric(vertical: 16),
//                       ),
//                       onSubmitted: (value) => searchOrder(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             SizedBox(height: 20),

//             // Action Buttons
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: _buildActionButton(
//                       icon: Icons.track_changes,
//                       title: "Track Order",
//                       color: Colors.orange,
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: _buildActionButton(
//                       icon: Icons.book,
//                       title: "Book Package",
//                       color: Colors.blue,
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: _buildActionButton(
//                       icon: Icons.support_agent,
//                       title: "Support",
//                       color: Colors.green,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             SizedBox(height: 24),

//             // Current Shipment Section
//             Expanded(
//               child: Obx(() {
//                 return orderListController.isLoading.isTrue
//                     ? Center(child: customLoader(AppColors.PRIMARY_COLOR))
//                     : SingleChildScrollView(
//                         padding: EdgeInsets.symmetric(horizontal: 20),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Section Header
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "Current Shipment",
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.black87,
//                                   ),
//                                 ),
//                                 TextButton(
//                                   onPressed: () => Get.back(),
//                                   child: Text(
//                                     "See all",
//                                     style: TextStyle(
//                                       color: Color(0xFF6C63FF),
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),

//                             SizedBox(height: 16),

//                             // Current Order Card
//                             if (orderListController
//                                 .foodCompletedOrdersList.isNotEmpty)
//                               _buildCurrentShipmentCard(orderListController
//                                   .foodCompletedOrdersList.first)
//                             else if (orderListController
//                                 .foodOrdersList.isNotEmpty)
//                               _buildCurrentShipmentCard(
//                                   orderListController.foodOrdersList.first)
//                             else
//                               _buildEmptyState(),
//                           ],
//                         ),
//                       );
//               }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildActionButton({
//     required IconData icon,
//     required String title,
//     required Color color,
//   }) {
//     return Container(
//       padding: EdgeInsets.symmetric(vertical: 16),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 24),
//           SizedBox(height: 4),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: color,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrentShipmentCard(dynamic order) {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 15,
//             offset: Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               // Package Icon
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.orange.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   Icons.inventory_2,
//                   color: Colors.orange,
//                   size: 24,
//                 ),
//               ),
//               SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Text(
//                     //   order.productName ?? "Macbook pro M2",
//                     //   style: TextStyle(
//                     //     fontSize: 16,
//                     //     fontWeight: FontWeight.bold,
//                     //     color: Colors.black87,
//                     //   ),
//                     // ),
//                     SizedBox(height: 4),
//                     // Text(
//                     //   "Tracking ID: ${order ?? order.id ?? 'TN213536401235'}",
//                     //   style: TextStyle(
//                     //     fontSize: 12,
//                     //     color: Colors.grey[600],
//                     //   ),
//                     //   ),
//                   ],
//                 ),
//               ),
//               Icon(Icons.more_vert, color: Colors.grey[400]),
//             ],
//           ),

//           SizedBox(height: 16),

//           // Address Information
//           _buildAddressRow(
//             icon: Icons.radio_button_checked,
//             color: Colors.green,
//             address: order.pickupAddress ?? "3/04 Mirpur 11, Dhaka",
//             label: "From",
//           ),

//           SizedBox(height: 12),

//           _buildAddressRow(
//             icon: Icons.location_on,
//             color: Colors.red,
//             address: order.deliveryAddress ?? "3/04 Mirpur 11, Dhaka",
//             label: "To",
//           ),

//           SizedBox(height: 16),

//           // Status
//           Row(
//             children: [
//               Container(
//                 width: 8,
//                 height: 8,
//                 decoration: BoxDecoration(
//                   color: Colors.orange,
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 "Status: ${order.status ?? 'Your package is in transit'}",
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.black87,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAddressRow({
//     required IconData icon,
//     required Color color,
//     required String address,
//     required String label,
//   }) {
//     return Row(
//       children: [
//         Icon(icon, color: color, size: 16),
//         SizedBox(width: 8),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               Text(
//                 address,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.black87,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildEmptyState() {
//     return Container(
//       padding: EdgeInsets.all(40),
//       child: Column(
//         children: [
//           Icon(
//             Icons.inventory_2_outlined,
//             size: 64,
//             color: Colors.grey[400],
//           ),
//           SizedBox(height: 16),
//           Text(
//             "No shipments found",
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey[600],
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             "Track your package by entering tracking number above",
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.grey[500],
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     searchController.dispose();
//     super.dispose();
//   }
// }

// // Extension for OrderListController
// extension OrderListControllerExtension on OrderListController {
//   // Add this method to your OrderListController class
//   Future<void> searchOrderByNumber(String orderNumber) async {
//     debugPrint(
//         '=========================searching order: $orderNumber=========================');
//     try {
//       isLoading(true);

//       var response = await ApiManager().requestAPi(
//         '${ApiConstant.user_orders_url}?page=$page&search=$orderNumber',
//         method: APIMethod.get,
//       );

//       var jsonData = jsonDecode(response.toString());

//       if (response != null && jsonData['status_code'] == 200) {
//         var data = foodOrderListResponseFromJson(response);

//         foodOrdersList.value = data.newOrders;

//         if (Get.isRegistered<OrderListController>()) {
//           update();
//         }
//       }

//       isLoading(false);
//     } catch (e, stacktrace) {
//       debugPrint('...........................Search Error..$stacktrace');
//       isLoading(false);
//     }
//   }
// }
