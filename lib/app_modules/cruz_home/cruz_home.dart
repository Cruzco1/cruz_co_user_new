import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/chack_prices/check_price.dart';
import 'package:truck_dropp/app_modules/create_delivery/sender_screen.dart';
import 'package:truck_dropp/app_modules/order_detail/model/food_order_list.dart';
import 'package:truck_dropp/app_modules/order_detail/order_detail_screen.dart';
import 'package:truck_dropp/app_modules/order_detail/user_orders_screen.dart';
// import 'package:truck_dropp/app_modules/orders/orders_screen.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';
import 'package:truck_dropp/utils/home_app_bar.dart';
import 'dart:async';

import '../../utils/Widgets/warning_bottomsheet.dart';
import '../../utils/loader/app_loader.dart';
import '../order_detail/controller/order_list_controller.dart';
import '../personal_info/controller/profle_controller.dart';

class CruzHome extends StatefulWidget {
  const CruzHome({super.key});

  @override
  State<CruzHome> createState() => _CruzHomeState();
}

class _CruzHomeState extends State<CruzHome> {
  final TextEditingController searchController = TextEditingController();
  bool isSearchMode = false;
  bool showSearchResults = false;
  Timer? _debounceTimer;
  final FocusNode _searchFocusNode = FocusNode();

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
    _loadInitialData();

    // Search focus listener
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus && mounted) {
        setState(() {
          showSearchResults = false;
        });
      }
    });
  }

  void _loadInitialData() {
    Future.microtask(() {
      if (mounted) {
        orderListController.firstLoadOrderList(loading: true);
      }
    });
  }

  void clearSearchTextField() {
    if (mounted) {
      searchController.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        isSearchMode = false;
        showSearchResults = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    // Cancel previous timer
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    if (value.isEmpty) {
      if (mounted) {
        setState(() {
          isSearchMode = false;
          showSearchResults = false;
        });
      }
      return;
    }

    // Set debounce timer for 500ms
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (value.isNotEmpty && mounted) {
        setState(() {
          isSearchMode = true;
          showSearchResults = true;
        });
        // API call for search
        orderListController.searchOrderByNumber(value,
            onClearSearch: () => clearSearchTextField());
      }
    });
  }

  void _clearSearch() {
    if (mounted) {
      setState(() {
        isSearchMode = false;
        showSearchResults = false;
      });
      searchController.clear();
      _searchFocusNode.unfocus();
      _loadInitialData();
    }
  }

  void _onSearchResultTap(dynamic order) {
    if (mounted) {
      setState(() {
        showSearchResults = false;
      });
      _searchFocusNode.unfocus();
      _viewOrderDetails(order);
    }
  }

  final controller = Get.put(PersonalInfoController());

  @override
  void dispose() {
    searchController.dispose();
    _debounceTimer?.cancel();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.WHITE_COLOR,
      body: RefreshIndicator(
        onRefresh: () async {
          _loadInitialData();
        },
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PrimaryAppBarHome(
                    isPrefix: false,
                    appBarColor: AppColors.WHITE_COLOR,
                  ),
                  //  _buildHeader(),
                  _buildTrackingSection(),
                  _buildActionCards(),
                  _buildShipmentsList(),
                ],
              ),
            ),
            // Search results dropdown
            //  if (showSearchResults) _buildSearchResultsDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, right: 8),
                      child: Obx(() {
                        final profileImage = controller.profileImage.value;
                        return profileImage.contains('cache')
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(60),
                                child: Image.file(
                                  File(profileImage),
                                  width: Get.height * 0.05,
                                  height: Get.height * 0.05,
                                  fit: BoxFit.fill,
                                ),
                              )
                            : AppCacheImageView(
                                borderRadius: 60,
                                imageUrl: (LoggedInUserData.instance.userData
                                            ?.image?.isNotEmpty ??
                                        false)
                                    ? ApiConstant.imageBaseUrl +
                                        LoggedInUserData
                                            .instance.userData!.image!
                                    : 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png',
                                width: Get.height * 0.05,
                                height: Get.height * 0.05,
                                isProfile: true,
                              );
                      }),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            text: _getUserDisplayName(),
                            size: AppDimensions.FONT_SIZE_22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.BLACK,
                          ),
                          // SizedBox(height: 4),
                          Obx(() => AppText(
                                text: orderListController
                                        .currentLocation.value.isNotEmpty
                                    ? orderListController.currentLocation.value
                                    : 'Search location...',
                                size: AppDimensions.FONT_SIZE_14,
                                fontWeight: FontWeight.w400,
                                color: AppColors.BLACK,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getUserDisplayName() {
    final userData = LoggedInUserData.instance.userData;
    if (userData == null) return 'Guest User';
    final firstName = userData.firstName ?? '';
    final lastName = userData.lastName ?? '';
    return '$firstName $lastName'.trim().isEmpty
        ? 'User'
        : '$firstName $lastName'.trim();
  }

  Widget _buildTrackingSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      decoration: BoxDecoration(
        color: AppColors.PRIMARY_COLOR,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Track your package",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Enter your tracking number to get real-time updates",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (isSearchMode)
                IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        focusNode: _searchFocusNode,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(
              RegExp(r'[0-9]')), // Only 1-9 numbers
          LengthLimitingTextInputFormatter(20), // Reasonable limit
        ],
        decoration: InputDecoration(
          hintText: "Enter tracking number (1-9 digits only)",
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
          suffixIcon: _buildSearchButton(),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onSubmitted: _onSearchChanged,
        onTap: () {
          if (searchController.text.isNotEmpty && isSearchMode) {
            setState(() {
              showSearchResults = true;
            });
          }
        },
        textInputAction: TextInputAction.search,
      ),
    );
  }

  Widget _buildSearchButton() {
    return Obx(() => orderListController.isSearchLoading.value
        ? Center(
            child: customLoader(AppColors.PRIMARY_COLOR),
          )
        : GestureDetector(
            onTap: () {
              if (searchController.text.isNotEmpty) {
                FocusScope.of(context).unfocus();
                _onSearchChanged(searchController.text);
              }
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.PRIMARY_COLOR,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 20,
              ),
            ),
          ));
  }

  Widget _buildSearchResultsDropdown() {
    return Positioned(
      top: 200, // Adjust based on your tracking section height
      left: 20,
      right: 20,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 300),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Obx(() {
          try {
            if (orderListController.isLoading.isTrue) {
              return Container(
                height: 100,
                child: Center(child: customLoader(AppColors.PRIMARY_COLOR)),
              );
            }

            final searchResults = orderListController.searchOrderList;

            if (searchResults == null || searchResults.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 8),
                    Text(
                      "No orders found",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Try different tracking number",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              itemCount: searchResults.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final order = searchResults[index];
                return ListTile(
                  onTap: () => _onSearchResultTap(order),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.local_shipping,
                      color: AppColors.PRIMARY_COLOR,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    "Order ID: ${order?.id?.toString() ?? 'N/A'}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order?.pickupAddress ?? "Pickup address not available",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color:
                              _getStatusColor(order?.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          order?.status ?? 'Unknown',
                          style: TextStyle(
                            fontSize: 10,
                            color: _getStatusColor(order?.status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                );
              },
            );
          } catch (e) {
            print('Error building search results: $e');
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    "Error loading results",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Please try again",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }
        }),
      ),
    );
  }

  Widget _buildActionCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionCard(
            icon: 'assets/images/createDelivery.png',
            title: 'Create Delivery',
            onTap: () => Get.to(() => SenderInfoScreen()),
          ),
          _buildActionCard(
              icon: 'assets/images/CheckPrices.png',
              title: 'Check Prices',
              onTap: () {
                Get.to(CheckPriceScreen());
              }),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: Get.width * 0.45,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.WHITE_COLOR,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  icon,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            AppText(
              text: title,
              size: AppDimensions.FONT_SIZE_14,
              fontWeight: FontWeight.w600,
              color: AppColors.BLACK,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildShipmentsList() {
    return Obx(() {
      if (orderListController.isLoading.isTrue) {
        return Container(
          height: 200,
          child: Center(child: customLoader(AppColors.PRIMARY_COLOR)),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(),
            const SizedBox(height: 4),
            _buildCurrentOrder(),
            const SizedBox(height: 20),
          ],
        ),
      );
    });
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Current Order",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        TextButton(
          onPressed: () {
            Get.to(OrdersScreen());
            // Navigate to OrdersScreen
          },
          child: Text(
            "See all",
            style: TextStyle(
              color: AppColors.PRIMARY_COLOR,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentOrder() {
    final orders = orderListController.foodOrdersList;

    if (orders.isEmpty) {
      return _buildEmptyState();
    }

    // Show only the first order from the list
    final firstOrder = orders.first;
    return _buildShipmentCard(firstOrder); // ✅ Show the actual order card
  }

  Widget _buildShipmentCard(NewOrder order) {
    return GestureDetector(
      onTap: () {
        Get.to(OrderDetailScreen(),
            arguments: {'orderNumber': order.id.toString()});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardHeader(order),
            const SizedBox(height: 0),
            _buildAddressInfo(order),
            const SizedBox(height: 16),
            _buildStatusInfo(order),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader(dynamic order) {
    return SizedBox(
      width: Get.width,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppCacheImageView(
                  imageUrl: order?.vehicle?.logo != null
                      ? ApiConstant.imageBaseUrl + order.vehicle!.logo
                      : '',
                  width: 100,
                  height: 100),
              const SizedBox(width: 15),
              Text(
                order?.vehicle?.name ?? 'Vehicle Name',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              )
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SizedBox(height: 4),
              Text(
                "Order: ${order?.id?.toString() ?? 'N/A'}",
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddressInfo(dynamic order) {
    return Column(
      children: [
        _buildAddressRow(
          icon: Icons.radio_button_checked,
          color: Colors.green,
          address: order?.pickupAddress ?? "Pickup address not available",
          label: "From",
        ),
        const SizedBox(height: 12),
        _buildAddressRow(
          icon: Icons.location_on,
          color: Colors.red,
          address: order?.deliveryAddress ?? "Delivery address not available",
          label: "To",
        ),
      ],
    );
  }

  Widget _buildAddressRow({
    required IconData icon,
    required Color color,
    required String address,
    required String label,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusInfo(dynamic order) {
    Color statusColor = _getStatusColor(order?.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            order?.status ?? 'Status not available',
            style: TextStyle(
              fontSize: 12,
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "No current orders",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Start by creating your first delivery or track an existing package using the tracking number",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => Get.to(() => SenderInfoScreen()),
            icon: const Icon(Icons.add),
            label: const Text('Start Order'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.PRIMARY_COLOR,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'in_transit':
      case 'in transit':
        return Colors.orange;
      case 'pending':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showComingSoonMessage(String feature) {
    Get.snackbar(
      'Coming Soon',
      '$feature feature will be available soon!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.PRIMARY_COLOR,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _trackOrder(dynamic order) {
    // Implement order tracking logic
    _showComingSoonMessage('Order Tracking');
  }

  void _viewOrderDetails(dynamic order) {
    // Navigate to order details screen
    _showComingSoonMessage('Order Details');
  }
}
