import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/order_detail/model/food_order_list.dart';
import 'package:truck_dropp/app_modules/order_detail/order_detail_screen.dart';
import 'package:truck_dropp/data/data_sources/logged_in_user_data.dart';

import '../../../../../Utils/app_imports/app_imports.dart';
import '../../../../../data/data_sources/remote/api_manager.dart';

class OrderListController extends GetxController {
  var isLoading = false.obs;

  var foodOrdersList = <NewOrder>[].obs;
  var searchOrderList = <NewOrder>[].obs;

  var foodCompletedOrdersList = <NewOrder>[].obs;
  var page = 1;
  var lastPage = 1;
  bool hasDataLoaded = false;
  @override
  void onInit() {
    getCurrentLocation();
    scrollController = ScrollController()..addListener(loadMoreOrderList);

    // Load data only once when controller is first created
    if (!hasDataLoaded) {
      firstLoadOrderList();
    }
    super.onInit();
    // scroll.addListener(_listener);
  }

  var isSearchLoading = false.obs;
  Future<void> searchOrderByNumber(String orderNumber,
      {VoidCallback? onClearSearch}) async {
    debugPrint(
        '=========================searching order: $orderNumber=========================');
    try {
      isSearchLoading(true);

      var response = await ApiManager().requestAPi(
        '${ApiConstant.searchOrder}?search=$orderNumber',
        method: APIMethod.post,
      );

      var jsonData = jsonDecode(response.toString());

      if (response != null && jsonData['status_code'] == 200) {
        var data = searchFoodOrderListResponseFromJson(response);

        searchOrderList.value = data.data;

        // Check if data array is empty
        if (data.data.isEmpty) {
          appToastView(title: 'Order not found');
        } else {
          // Check if first item has valid ID
          if (data.data.first.id.toString().isNotEmpty) {
            onClearSearch?.call();
            Get.to(OrderDetailScreen(),
                arguments: {'orderNumber': data.data.first.id});
          } else {
            appToastView(title: 'Order Id not found');
          }
        }

        if (Get.isRegistered<OrderListController>()) {
          update();
        }
      } else {
        // Handle non-200 status codes
        appToastView(title: 'Failed to search order');
      }

      isSearchLoading(false);
    } catch (e, stacktrace) {
      debugPrint('...........................Search Error..$stacktrace');
      appToastView(title: 'Something went wrong');
      isSearchLoading(false);
    } finally {
      isSearchLoading(false);
    }
  }

  RxString currentLocation = ''.obs;

// Location get karne ke liye yeh method add karein
  Future<void> getCurrentLocation() async {
    try {
      // Permission check karo
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          currentLocation.value = 'Location permission denied';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        currentLocation.value = 'Location permission permanently denied';
        return;
      }

      // Current position get karo
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Geocoding se address get karo
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        currentLocation.value =
            '${place.name} ${place.subLocality} ${place.locality} ${place.administrativeArea} , ${place.country}';
      }
    } catch (e) {
      currentLocation.value = 'Unable to get location';
      debugPrint('Location error: $e');
    }
  }

  firstLoadOrderList({bool loading = true}) async {
    debugPrint(
        '=========================start get orderList=========================');
    try {
      if (loading) isLoading(true);

      var response = await ApiManager().requestAPi(
        '${ApiConstant.user_orders_url}?page=$page?id=',
        method: APIMethod.get,
      );

      var jsonData = jsonDecode(response.toString());

      if (response != null && jsonData['status_code'] == 200) {
        debugPrint(
            ".................New orders count: ${jsonData['data']['new_orders']}");

        var data = foodOrderListResponseFromJson(response);

        debugPrint("New orders count: ${data.newOrders.length}");
        // debugPrint(
        //     "Completed orders count: ${data.completedOrders?.data?.length}");

        // if (!foodOrdersList.isClosed) {
        foodOrdersList.value = data.newOrders;
        // }
        // if (!foodCompletedOrdersList.isClosed) {
        //  foodCompletedOrdersList.value = data.completedOrders?.data ?? [];
        //  }

        if (Get.isRegistered<OrderListController>()) {
          update();
        }

        debugPrint('this is last page ${data.newOrders.length}');
      }

      isLoading(false);
    } catch (e, stacktrace) {
      debugPrint('...........................Error..$stacktrace');
      isLoading(false);
    }
  }

  ScrollController? scrollController;

  var hasNextPage = true.obs;
  var isLoadMoreRunning = false.obs;
  var isFirstLoadRunning = false.obs;

  loadMoreOrderList() async {
    if (hasNextPage.isTrue &&
        isFirstLoadRunning.isFalse &&
        isLoadMoreRunning.isFalse &&
        scrollController!.position.extentAfter < 300) {
      isLoadMoreRunning(true);

      if (page < lastPage) {
        try {
          page += 1;
          var response = await ApiManager().requestAPi(
              '${ApiConstant.user_orders_url}/${LoggedInUserData.instance.userData!.id}?page=$page',
              method: APIMethod.get);
          var jsonData = jsonDecode(response.toString());
          if (jsonData['status'] == 200) {
            var data = foodOrderListResponseFromJson(response);
            // LoggedInUserData.instance.restLogoBaseUrl =
            //     '${data.baseUrlRestaurantLogo}/';
            foodOrdersList.addAll(data.newOrders);
            //    foodCompletedOrdersList.addAll(data.completedOrders!.data);
            update();
            //  lastPage = data.completedOrders!.lastPage;
            isLoadMoreRunning(false);
          } else {
            isLoadMoreRunning(false);
            debugPrint('response in else part ${response.body}');
          }
        } catch (e) {
          isLoadMoreRunning(false);
          debugPrint('error $e');
        }
      } else {
        isLoadMoreRunning(false);
        hasNextPage(false);
      }
    }
  }

  cancelUserOrder(String? requestId) async {
    debugPrint(
        '=========================Cancel User Order=========================');
    isLoading(true);
    var response = await ApiManager().requestAPi(
      ApiConstant.cancel_request_by_user,
      data: {"request_id": requestId},
    );
    if (response != null) {
      var jsonData = jsonDecode(response.toString());
      if (jsonData['status'] == 200) {
        // var data = cancelOrderResponseFromJson(response);
        Get.back();
        // firstLoadDeliveryOrderList();
        appToastView(title: jsonData['message'].toString());
        update();
      } else {
        appToastView(title: jsonData['message'].toString());
      }
    } else {}
    isLoading(false);
    isLoading(false);
  }

  // getFoodOrderList() async {
  //   debugPrint(
  //       '=========================start get Order list=========================');
  //   isLoading(true);
  //   // try {
  //   var response = await ApiManager().requestAPi(
  //       '${ApiConstant.user_orders_url}/${LoggedInUserData.instance.userData!.userId}',
  //       method: APIMethod.get);
  //   if (response != null) {
  //     var jsonData = jsonDecode(response.toString());
  //     if (jsonData['status'] == 200) {
  //       var data = foodOrderListResponseFromJson(response);
  //       LoggedInUserData.instance.restLogoBaseUrl =
  //           '${data.baseUrlRestaurantLogo}/';
  //       foodOrdersList.value = data.newOrders;
  //       foodCompletedOrdersList.value = data.completedOrders!.data;
  //       update();
  //     } else {
  //       appToastView(title: jsonData['message'].toString());
  //     }
  //   } else {}
  //   isLoading(false);
  //   // } catch (e) {
  //   isLoading(false);
  //   //   if (kDebugMode) {
  //   //     print(e.toString());
  //   //   //}
  //   // }
  // }

  // var packagesOrders = Rxn<DeliveryOrderData>();

  // var packagesOrders = <DeliveryOrderData>[].obs;
  // var loadMorePackagesOrders = <DeliveryOrderData>[].obs;
  var deliveryPage = 1;
  var deliveryLastPage = 1;

  var deliveryHasNextPage = true.obs;
  var deliveryIsLoadMoreRunning = true.obs;
  var deliveryIsFirstLoadRunning = true.obs;

  // getPackagesOrders() async {
  //   debugPrint(
  //       '=========================Packages Order list=========================');
  //   isLoading(true);
  //   var response = await ApiManager().requestAPi(
  //     ApiConstant.user_get_request_url,
  //     data: {"user_id": LoggedInUserData.instance.userData!.userId},
  //   );
  //   if (response != null) {
  //     var jsonData = jsonDecode(response.toString());
  //     if (jsonData['status'] == 200) {
  //       var data = userOrdersResponseFromJson(response);
  //       packagesOrders.value = data.pending;
  //       update();
  //     } else {
  //       appToastView(title: jsonData['message'].toString());
  //     }
  //   } else {}
  //   isLoading(false);
  //   isLoading(false);
  // }

  // firstLoadDeliveryOrderList() async {
  //   debugPrint(
  //       '=========================Delivery Order=========================');
  //   isLoading(true);
  //
  //   var response = await ApiManager().requestAPi(
  //     ApiConstant.user_get_request_url,
  //     data: {"user_id": LoggedInUserData.instance.userData!.id},
  //   );
  //   var jsonData = jsonDecode(response.toString());
  //
  //   if (response != null) {
  //     if (jsonData['status'] == 200) {
  //       var data = userOrdersResponseFromJson(response);
  //       packagesOrders.value = data.pending;
  //       loadMorePackagesOrders.value = data.past.data;
  //       update();
  //       deliveryLastPage = data.past.lastPage;
  //     } else {
  //       appToastView(title: jsonData['message'].toString());
  //     }
  //   } else {}
  //   isLoading(false);
  // }

  // loadMoreDeliveryOrders() async {
  //   if (deliveryHasNextPage.isTrue &&
  //       deliveryIsFirstLoadRunning.isFalse &&
  //       deliveryIsLoadMoreRunning.isFalse &&
  //       deliveryScrollController!.position.extentAfter < 300) {
  //     deliveryIsLoadMoreRunning(true);
  //     if (deliveryPage < deliveryLastPage) {
  //       deliveryPage += 1;
  //       var response = await ApiManager().requestAPi(
  //         ApiConstant.user_get_request_url,
  //         data: {"user_id": LoggedInUserData.instance.userData!.id},
  //       );
  //
  //       var jsonData = jsonDecode(response.toString());
  //       if (jsonData['status'] == 200) {
  //         var data = userOrdersResponseFromJson(response);
  //         packagesOrders.addAll(data.pending);
  //         loadMorePackagesOrders.addAll(data.past.data);
  //         update();
  //         deliveryLastPage = data.past.lastPage;
  //       } else {
  //         debugPrint('response in else part ${response.body}');
  //       }
  //       deliveryIsLoadMoreRunning(false);
  //     } else {
  //       deliveryIsLoadMoreRunning(false);
  //       deliveryHasNextPage(false);
  //     }
  //   }
  // }

  // var deliveryOrderData = Rxn<DeliveryOrderDetailData>();

  deliveryOrderDetail(String orderId) async {
    isLoading(true);
    var response = await ApiManager().requestAPi(ApiConstant.get_ride_details,
        data: {"request_id": orderId});
    var jsonData = jsonDecode(response.toString());
    if (response != null) {
      if (jsonData["status"] == 200) {
        // var data = deliveryOrderDetailFromJson(response);
        // deliveryOrderData.value = data.data;

        isLoading(false);
        Get.toNamed(Routes.scheduledOrderDetail);
      } else {
        appToastView(title: jsonData['message'].toString());
        isLoading(false);
      }
    } else {
      isLoading(false);
    }
  }
}
