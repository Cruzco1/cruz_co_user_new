// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:truck_dropp/app_modules/create_delivery/model/additional_information_model.dart';

// import '../../utils/Themes/AppColors.dart';
// import 'controller/create_delivery_controller.dart';
// import 'order_summary_screen.dart';

// class CourierInformationScreen extends StatefulWidget {
//   final String title;
//   final String description;
//   final Function(PackageInformation)? onInformationComplete;

//   const CourierInformationScreen({
//     Key? key,
//     this.title = 'Package Information',
//     this.description =
//         'Please provide complete package details for accurate delivery',
//     this.onInformationComplete,
//   }) : super(key: key);

//   @override
//   State<CourierInformationScreen> createState() =>
//       _CourierInformationScreenState();
// }

// class _CourierInformationScreenState extends State<CourierInformationScreen> {
//   List<String> selectedImages = [];
//   final ImagePicker _picker = ImagePicker();

//   // Form Controllers
//   final TextEditingController _weightController = TextEditingController();
//   final TextEditingController _notesController = TextEditingController();

//   // Form Key
//   final _formKey = GlobalKey<FormState>();

//   // Selection Variables - DEFAULT VALUES SET
//   String selectedParcelType = '';
//   String selectedWeightUnit = 'lbs'; // Default lbs
//   int selectedQuantity = 1; // Default 1
//   final deliveryController = Get.isRegistered()
//       ? Get.find<DeliveryController>()
//       : Get.put(DeliveryController());

//   @override
//   void initState() {
//     deliveryController.getCategoryList();
//     // TODO: implement initState
//     super.initState();
//   }

//   // Parcel Types
//   final List<Map<String, dynamic>> parcelTypes = [
//     {
//       'name': 'Documents',
//       'icon': Icons.description,
//       'description': 'Papers, certificates, contracts'
//     },
//     {
//       'name': 'Electronics',
//       'icon': Icons.devices,
//       'description': 'Mobile, laptop, gadgets'
//     },
//     {
//       'name': 'Clothing',
//       'icon': Icons.checkroom,
//       'description': 'Garments, shoes, accessories'
//     },
//     {
//       'name': 'Food Items',
//       'icon': Icons.restaurant,
//       'description': 'Perishable and non-perishable'
//     },
//     {
//       'name': 'Medicine',
//       'icon': Icons.medical_services,
//       'description': 'Pharmaceutical products'
//     },
//     {
//       'name': 'Gifts',
//       'icon': Icons.card_giftcard,
//       'description': 'Present items, flowers'
//     },
//     {
//       'name': 'Books',
//       'icon': Icons.menu_book,
//       'description': 'Educational materials'
//     },
//     {
//       'name': 'Other',
//       'icon': Icons.inventory_2,
//       'description': 'Miscellaneous items'
//     },
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: AppColors.PRIMARY_COLOR,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           widget.title,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 18,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         elevation: 0,
//       ),
//       body: Form(
//         key: _formKey,
//         child: Column(
//           children: [
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(20.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Package Type Selection
//                     _buildSectionTitle('Package Type'),
//                     const SizedBox(height: 12),
//                     _buildParcelTypeDropdown(),
//                     const SizedBox(height: 20),

//                     // Weight & Quantity Row
//                     Row(
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildSectionTitle('Weight'),
//                               const SizedBox(height: 8),
//                               _buildWeightInput(),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         Expanded(
//                           flex: 1,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildSectionTitle('Quantity'),
//                               const SizedBox(height: 8),
//                               _buildQuantityDropdown(),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),

//                     // Additional Notes
//                     _buildSectionTitle('Additional Notes'),
//                     const SizedBox(height: 12),
//                     _buildTextField(
//                       controller: _notesController,
//                       hint:
//                           'Any special handling instructions or notes for the courier',
//                       maxLines: 3,
//                     ),
//                     const SizedBox(height: 20),

//                     // Image Upload Section
//                     _buildSectionTitle('Package Photos'),
//                     const SizedBox(height: 12),
//                     _buildImageSection(),
//                     const SizedBox(height: 30),
//                   ],
//                 ),
//               ),
//             ),

//             // Continue Button
//             _buildContinueButton(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Text(
//       title,
//       style: const TextStyle(
//         fontSize: 16,
//         fontWeight: FontWeight.w600,
//         color: Colors.black87,
//       ),
//     );
//   }

//   Widget _buildParcelTypeDropdown() {
//     return Container(
//       width: Get.width,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: Colors.grey[300]!,
//         ),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           dropdownColor: AppColors.WHITE_COLOR,
//           value: selectedParcelType.isEmpty ? null : selectedParcelType,
//           hint: Text(
//             'Select Package Type',
//             style: TextStyle(
//               color: Colors.grey,
//               fontSize: 15,
//             ),
//           ),
//           icon: const Icon(Icons.keyboard_arrow_down),
//           isExpanded: true,
//           onChanged: (String? newValue) {
//             setState(() {
//               selectedParcelType = newValue ?? '';
//             });
//           },
//           items: parcelTypes.map<DropdownMenuItem<String>>((type) {
//             return DropdownMenuItem<String>(
//               value: type['name'],
//               child: Row(
//                 children: [
//                   Icon(
//                     type['icon'],
//                     size: 20,
//                     color: AppColors.PRIMARY_COLOR,
//                   ),
//                   const SizedBox(width: 12),
//                   Text(type['name']),
//                 ],
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   Widget _buildWeightInput() {
//     return Row(
//       children: [
//         Expanded(
//           flex: 3,
//           child: _buildTextField(
//             controller: _weightController,
//             hint: 'Enter weight',
//             keyboardType: TextInputType.number,
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Weight is required';
//               }
//               final weight = double.tryParse(value);
//               if (weight == null || weight <= 0) {
//                 return 'Enter valid weight';
//               }
//               return null;
//             },
//           ),
//         ),
//         const SizedBox(width: 4),
//         Expanded(
//           flex: 2,
//           child: Container(
//             height: 50,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.grey[300]!),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<String>(
//                 dropdownColor: AppColors.WHITE_COLOR,
//                 value: selectedWeightUnit,
//                 onChanged: (value) {
//                   setState(() {
//                     selectedWeightUnit = value!;
//                   });
//                 },
//                 items: ['lbs', 'g'].map((unit) {
//                   return DropdownMenuItem(
//                     value: unit,
//                     child: Text(unit),
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildQuantityDropdown() {
//     return Container(
//       height: 50,
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey[300]!),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<int>(
//           dropdownColor: AppColors.WHITE_COLOR,
//           value: selectedQuantity,
//           icon: const Icon(Icons.keyboard_arrow_down),
//           isExpanded: true,
//           onChanged: (int? newValue) {
//             setState(() {
//               selectedQuantity = newValue ?? 1;
//             });
//           },
//           items: List.generate(50, (index) => index + 1)
//               .map<DropdownMenuItem<int>>((int value) {
//             return DropdownMenuItem<int>(
//               value: value,
//               child: Text('$value'),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     int maxLines = 1,
//     TextInputType? keyboardType,
//     String? Function(String?)? validator,
//     IconData? prefixIcon,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey[300]!),
//       ),
//       child: TextFormField(
//         controller: controller,
//         maxLines: maxLines,
//         keyboardType: keyboardType,
//         validator: validator,
//         onChanged: (value) {
//           // Trigger rebuild to update button state
//           setState(() {});
//         },
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: TextStyle(color: Colors.grey[500]),
//           prefixIcon: prefixIcon != null
//               ? Icon(prefixIcon, color: Colors.grey[600])
//               : null,
//           border: InputBorder.none,
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//         ),
//       ),
//     );
//   }

//   Widget _buildImageSection() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[300]!),
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           if (selectedImages.isEmpty)
//             _buildEmptyImageState()
//           else
//             _buildImageGrid(),
//           const SizedBox(height: 12),
//           Text(
//             'Add photos of your package for better handling (Optional)',
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.grey[600],
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyImageState() {
//     return GestureDetector(
//       onTap: _showImagePickerBottomSheet,
//       child: Container(
//         height: 120,
//         decoration: BoxDecoration(
//           color: Colors.grey[50],
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: Colors.grey[300]!,
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.add_photo_alternate_outlined,
//                 size: 40,
//                 color: Colors.grey[400],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Add Photos',
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.grey[600],
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildImageGrid() {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 4,
//         crossAxisSpacing: 8,
//         mainAxisSpacing: 8,
//         childAspectRatio: 1,
//       ),
//       itemCount: selectedImages.length + (selectedImages.length < 5 ? 1 : 0),
//       itemBuilder: (context, index) {
//         if (index == selectedImages.length) {
//           return GestureDetector(
//             onTap: _showImagePickerBottomSheet,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(
//                   color: AppColors.PRIMARY_COLOR.withOpacity(0.3),
//                 ),
//               ),
//               child: Icon(
//                 Icons.add,
//                 size: 24,
//                 color: AppColors.PRIMARY_COLOR,
//               ),
//             ),
//           );
//         }

//         return Stack(
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 image: DecorationImage(
//                   image: FileImage(File(selectedImages[index])),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 2,
//               right: 2,
//               child: GestureDetector(
//                 onTap: () => _removeImage(index),
//                 child: Container(
//                   width: 20,
//                   height: 20,
//                   decoration: const BoxDecoration(
//                     color: Colors.red,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.close,
//                     size: 12,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildContinueButton() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SizedBox(
//         width: Get.width,
//         height: 50,
//         child: ElevatedButton(
//           onPressed: _canContinue() ? _handleContinue : null,
//           style: ElevatedButton.styleFrom(
//             backgroundColor:
//                 _canContinue() ? AppColors.PRIMARY_COLOR : Colors.grey[400],
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//             elevation: 0,
//           ),
//           child: const Text(
//             'Continue',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _showImagePickerBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => Container(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Choose Image Source',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _buildImageSourceOption(
//                   icon: Icons.photo_camera,
//                   label: 'Camera',
//                   onTap: () => _pickImage(ImageSource.camera),
//                 ),
//                 _buildImageSourceOption(
//                   icon: Icons.photo_library,
//                   label: 'Gallery',
//                   onTap: () => _pickImage(ImageSource.gallery),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildImageSourceOption({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         children: [
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               icon,
//               size: 30,
//               color: AppColors.PRIMARY_COLOR,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _pickImage(ImageSource source) async {
//     Navigator.pop(context);

//     if (selectedImages.length >= 5) {
//       _showSnackBar('Maximum 5 images allowed');
//       return;
//     }

//     try {
//       final XFile? pickedFile = await _picker.pickImage(
//         source: source,
//         maxWidth: 1800,
//         maxHeight: 1800,
//         imageQuality: 85,
//       );

//       if (pickedFile != null) {
//         setState(() {
//           selectedImages.add(pickedFile.path);
//         });
//       }
//     } catch (e) {
//       _showSnackBar('Error picking image: $e');
//     }
//   }

//   void _removeImage(int index) {
//     setState(() {
//       selectedImages.removeAt(index);
//     });
//   }

//   // UPDATED: Sirf Package Type aur Weight check karna hai
//   bool _canContinue() {
//     return selectedParcelType.isNotEmpty &&
//         _weightController.text.isNotEmpty &&
//         double.tryParse(_weightController.text) != null &&
//         double.parse(_weightController.text) > 0;
//   }

//   PackageInformation _createPackageInfo() {
//     return PackageInformation(
//       parcelType: selectedParcelType,
//       weight: double.tryParse(_weightController.text) ?? 0.0,
//       weightUnit: selectedWeightUnit, // Default: lbs
//       quantity: selectedQuantity, // Default: 1
//       additionalNotes:
//           _notesController.text.isEmpty ? null : _notesController.text,
//       images: selectedImages,
//     );
//   }

//   void _handleContinue() {
//     if (!_canContinue()) {
//       _showSnackBar('Please fill all required fields');
//       return;
//     }

//     final packageInfo = _createPackageInfo();

//     // Validate using model
//     if (!packageInfo.isValid) {
//       _showSnackBar('Please check your input values');
//       return;
//     }

//     // Call callback if provided
//     if (widget.onInformationComplete != null) {
//       widget.onInformationComplete!(packageInfo);
//     }

//     // Navigate to next screen
//     Get.to(() => OrderSummaryScreen(
//           additionalNotes: packageInfo,
//         ));
//   }

//   void _showSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _weightController.dispose();
//     _notesController.dispose();
//     super.dispose();
//   }
// }
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:truck_dropp/Utils/Loader/app_loader.dart';
import 'package:truck_dropp/app_modules/create_delivery/model/additional_information_model.dart';
import 'package:truck_dropp/utils/app_imports/app_imports.dart';

import '../../utils/Themes/AppColors.dart';
import 'controller/create_delivery_controller.dart';
import 'order_summary_screen.dart';

class CourierInformationScreen extends StatefulWidget {
  final String title;
  final String description;
  final Function(PackageInformation)? onInformationComplete;

  const CourierInformationScreen({
    Key? key,
    this.title = 'Package Information',
    this.description =
        'Please provide complete package details for accurate delivery',
    this.onInformationComplete,
  }) : super(key: key);

  @override
  State<CourierInformationScreen> createState() =>
      _CourierInformationScreenState();
}

class _CourierInformationScreenState extends State<CourierInformationScreen> {
  List<String> selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  // Form Controllers
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Form Key
  final _formKey = GlobalKey<FormState>();

  // Selection Variables
  String selectedParcelType = '';
  int? selectedCategoryId; // Store category ID
  String selectedWeightUnit = 'lbs';
  int selectedQuantity = 1;

  final deliveryController = Get.isRegistered<DeliveryController>()
      ? Get.find<DeliveryController>()
      : Get.put(DeliveryController());

  @override
  void initState() {
    super.initState();
    deliveryController.getCategoryList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.PRIMARY_COLOR,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Package Type Selection
                    _buildSectionTitle('Select Service Type'),
                    const SizedBox(height: 12),
                    _buildParcelTypeDropdown(),
                    const SizedBox(height: 20),

                    // Weight & Quantity Row
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle('Weight'),
                              const SizedBox(height: 8),
                              _buildWeightInput(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle('Quantity'),
                              const SizedBox(height: 8),
                              _buildQuantityDropdown(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Additional Notes
                    _buildSectionTitle('Additional Notes'),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _notesController,
                      hint:
                          'Any special handling instructions or notes for the courier',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),

                    // Image Upload Section
                    _buildSectionTitle('Package Photos'),
                    const SizedBox(height: 12),
                    _buildImageSection(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Continue Button
            _buildContinueButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildParcelTypeDropdown() {
    return Obx(() {
      // Show loading indicator
      if (deliveryController.isCategoryLoading.value) {
        return Container(
          width: Get.width,
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: const Center(
            child: SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      }

      // Show empty state if no categories
      if (deliveryController.categoryList.isEmpty) {
        return Container(
          width: Get.width,
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Center(
            child: Text(
              'No Service available',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        );
      }

      // Show dropdown with categories from API
      return Container(
        width: Get.width,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            dropdownColor: AppColors.WHITE_COLOR,
            value: selectedCategoryId,
            hint: const Text(
              'Select Service Type',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
            icon: const Icon(Icons.keyboard_arrow_down),
            isExpanded: true,
            onChanged: (int? newValue) {
              setState(() {
                selectedCategoryId = newValue;
                // Find the category name
                final category = deliveryController.categoryList
                    .firstWhere((cat) => cat.id == newValue);
                selectedParcelType = category.name;
              });
            },
            items: deliveryController.categoryList
                .map<DropdownMenuItem<int>>((category) {
              return DropdownMenuItem<int>(
                value: category.id,
                child: Row(
                  children: [
                    CachedNetworkImage(
                      height: 26,
                      width: 26,
                      imageUrl: ApiConstant.imageBaseUrl + category.image,
                      placeholder: (context, url) =>
                          customLoader(AppColors.PRIMARY_COLOR),
                      errorWidget: (context, url, error) => Icon(
                        deliveryController.getCategoryIcon(category.name),
                        size: 20,
                        color: AppColors.PRIMARY_COLOR,
                      ),
                    ),
                    // Icon(
                    //   deliveryController.getCategoryIcon(category.name),
                    //   size: 20,
                    //   color: AppColors.PRIMARY_COLOR,
                    // ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            category.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (category.description.isNotEmpty)
                            Text(
                              category.description,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildWeightInput() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _buildTextField(
            controller: _weightController,
            hint: 'Enter weight',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Weight is required';
              }
              final weight = double.tryParse(value);
              if (weight == null || weight <= 0) {
                return 'Enter valid weight';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 2,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: AppColors.WHITE_COLOR,
                value: selectedWeightUnit,
                onChanged: (value) {
                  setState(() {
                    selectedWeightUnit = value!;
                  });
                },
                items: ['lbs', 'g'].map((unit) {
                  return DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityDropdown() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          dropdownColor: AppColors.WHITE_COLOR,
          value: selectedQuantity,
          icon: const Icon(Icons.keyboard_arrow_down),
          isExpanded: true,
          onChanged: (int? newValue) {
            setState(() {
              selectedQuantity = newValue ?? 1;
            });
          },
          items: List.generate(50, (index) => index + 1)
              .map<DropdownMenuItem<int>>((int value) {
            return DropdownMenuItem<int>(
              value: value,
              child: Text('$value'),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    IconData? prefixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        onChanged: (value) {
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: Colors.grey[600])
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (selectedImages.isEmpty)
            _buildEmptyImageState()
          else
            _buildImageGrid(),
          const SizedBox(height: 12),
          Text(
            'Add photos of your package for better handling (Optional)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyImageState() {
    return GestureDetector(
      onTap: _showImagePickerBottomSheet,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 40,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 8),
              Text(
                'Add Photos',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: selectedImages.length + (selectedImages.length < 5 ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == selectedImages.length) {
          return GestureDetector(
            onTap: _showImagePickerBottomSheet,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.PRIMARY_COLOR.withOpacity(0.3),
                ),
              ),
              child: Icon(
                Icons.add,
                size: 24,
                color: AppColors.PRIMARY_COLOR,
              ),
            ),
          );
        }

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: FileImage(File(selectedImages[index])),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: GestureDetector(
                onTap: () => _removeImage(index),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContinueButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: Get.width,
        height: 50,
        child: ElevatedButton(
          onPressed: _canContinue() ? _handleContinue : null,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                _canContinue() ? AppColors.PRIMARY_COLOR : Colors.grey[400],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _showImagePickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose Image Source',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  icon: Icons.photo_camera,
                  label: 'Camera',
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                _buildImageSourceOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.PRIMARY_COLOR.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 30,
              color: AppColors.PRIMARY_COLOR,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);

    if (selectedImages.length >= 5) {
      _showSnackBar('Maximum 5 images allowed');
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          selectedImages.add(pickedFile.path);
        });
      }
    } catch (e) {
      _showSnackBar('Error picking image: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  bool _canContinue() {
    return selectedParcelType.isNotEmpty &&
        _weightController.text.isNotEmpty &&
        double.tryParse(_weightController.text) != null &&
        double.parse(_weightController.text) > 0;
  }

  PackageInformation _createPackageInfo() {
    return PackageInformation(
      parcelType: selectedCategoryId.toString(),
      weight: double.tryParse(_weightController.text) ?? 0.0,
      weightUnit: selectedWeightUnit,
      quantity: selectedQuantity,
      additionalNotes:
          _notesController.text.isEmpty ? null : _notesController.text,
      images: selectedImages,
    );
  }

  void _handleContinue() {
    if (!_canContinue()) {
      _showSnackBar('Please fill all required fields');
      return;
    }

    final packageInfo = _createPackageInfo();

    if (!packageInfo.isValid) {
      _showSnackBar('Please check your input values');
      return;
    }

    if (widget.onInformationComplete != null) {
      widget.onInformationComplete!(packageInfo);
    }
    debugPrint('.......................packageInfo:...${packageInfo.toJson()}');
    Get.to(() => OrderSummaryScreen(
          additionalNotes: packageInfo,
        ));
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
