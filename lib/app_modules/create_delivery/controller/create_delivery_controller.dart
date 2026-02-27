// controllers/delivery_controller.dart
import 'package:get/get.dart';
import 'package:truck_dropp/app_modules/create_delivery/model/create_delivery_model.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../../data/data_sources/remote/api_manager.dart';
import '../model/category_model.dart';
// import '../models/delivery_info_model.dart';

class DeliveryController extends GetxController {
  // Store delivery information
  SenderInfo? senderInfo;
  ReceiverInfo? receiverInfo;

  // Observable for tracking completion
  RxBool isSenderCompleted = false.obs;
  RxBool isReceiverCompleted = false.obs;

  // Add a flag to track if delivery is complete
  RxBool isDeliveryComplete = false.obs;

  // Save sender information
  void saveSenderInfo({
    required String name,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    bool saveDetails = false,
  }) {
    senderInfo = SenderInfo(
      name: name,
      phoneNumber: phoneNumber,
      address: address,
      latitude: latitude,
      longitude: longitude,
      saveDetails: saveDetails,
    );
    isSenderCompleted.value = true;

    print('Sender Info Saved: ${senderInfo!.toJson()}');
  }

  // Save receiver information
  void saveReceiverInfo({
    required String name,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
  }) {
    receiverInfo = ReceiverInfo(
      name: name,
      phoneNumber: phoneNumber,
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
    isReceiverCompleted.value = true;

    print('Receiver Info Saved: ${receiverInfo!.toJson()}');
  }

 RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  RxBool isCategoryLoading = false.obs;

Future<void> getCategoryList() async {
  try {
    isCategoryLoading.value = true;
    
    var response = await ApiManager().requestAPi(
      ApiConstant.categoryList,
      method: APIMethod.get,
    );
    
    debugPrint('...............apiResponse.......$response');
    debugPrint('Response type: ${response.runtimeType}');
    
    if (response != null) {
      // Check if response is a String and decode it
      Map<String, dynamic> jsonData;
      
      if (response is String) {
        jsonData = json.decode(response);
      } else if (response is Map<String, dynamic>) {
        jsonData = response;
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
      
      // Parse response
      CategoryResponse categoryResponse = CategoryResponse.fromJson(jsonData);
      
      if (categoryResponse.statusCode == 200) {
        categoryList.value = categoryResponse.data;
        debugPrint('Categories loaded: ${categoryList.length}');
      } else {
        debugPrint('Error: ${categoryResponse.message}');
      }
    }
  } catch (e) {
    debugPrint('Error in getCategoryList: $e');
  } finally {
    isCategoryLoading.value = false;
  }
}

  // Helper method to get icon based on category name
  IconData getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'documents':
        return Icons.description;
      case 'electronics':
        return Icons.devices;
      case 'clothing':
        return Icons.checkroom;
      case 'food items':
      case 'food':
        return Icons.restaurant;
      case 'medicine':
        return Icons.medical_services;
      case 'gifts':
        return Icons.card_giftcard;
      case 'books':
        return Icons.menu_book;
      default:
        return Icons.inventory_2;
    }
  }

  // Create complete delivery info
  DeliveryInfoModel? getCompleteDeliveryInfo() {
    if (senderInfo != null && receiverInfo != null) {
      return DeliveryInfoModel(
        sender: senderInfo!,
        receiver: receiverInfo!,
      );
    }
    return null;
  }

  // Save complete delivery (call your API here) - FIXED: Don't reset data immediately
  Future<void> saveCompleteDelivery() async {
    final deliveryInfo = getCompleteDeliveryInfo();

    if (deliveryInfo != null) {
      print('Complete Delivery Info:');
      print(deliveryInfo.toJson());

      // Mark delivery as complete but DON'T reset data yet
      isDeliveryComplete.value = true;

      // TODO: Call your API here
      // await ApiService.createDelivery(deliveryInfo.toJson());

      // Show success message
      // Get.snackbar(
      //   "Success",
      //   "Delivery information saved successfully!",
      //   backgroundColor: Get.theme.primaryColor,
      //   colorText: Get.theme.colorScheme.onPrimary,
      // );

      // DON'T call resetDeliveryInfo() here anymore
      // resetDeliveryInfo(); // REMOVED THIS LINE
    } else {
      // Get.snackbar("Error", "Missing delivery information");
    }
  }

  // Add method to reset data only when needed (e.g., after final booking)
  void resetDeliveryInfoAfterBooking() {
    senderInfo = null;
    receiverInfo = null;
    isSenderCompleted.value = false;
    isReceiverCompleted.value = false;
    isDeliveryComplete.value = false;
  }

  // Reset all data - keep this for other use cases
  void resetDeliveryInfo() {
    senderInfo = null;
    receiverInfo = null;
    isSenderCompleted.value = false;
    isReceiverCompleted.value = false;
    isDeliveryComplete.value = false;
  }

  // Get sender info for editing
  SenderInfo? getSenderInfo() => senderInfo;

  // Get receiver info for editing
  ReceiverInfo? getReceiverInfo() => receiverInfo;

  // Add method to check if delivery info is available
  bool hasDeliveryInfo() {
    return senderInfo != null && receiverInfo != null;
  }

  // Add method to validate delivery info
  bool validateDeliveryInfo() {
    if (senderInfo == null) {
      print('Sender info is null');
      return false;
    }
    if (receiverInfo == null) {
      print('Receiver info is null');
      return false;
    }

    // Additional validation
    if (senderInfo!.latitude == 0.0 || senderInfo!.longitude == 0.0) {
      print('Invalid sender coordinates');
      return false;
    }

    if (receiverInfo!.latitude == 0.0 || receiverInfo!.longitude == 0.0) {
      print('Invalid receiver coordinates');
      return false;
    }

    return true;
  }
}
