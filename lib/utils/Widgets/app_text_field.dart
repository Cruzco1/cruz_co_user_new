import 'package:get/get.dart';

import '../../Utils/app_imports/app_imports.dart';

class AppTextField extends StatefulWidget {
  String hint;
  TextEditingController? controller;
  bool isPrefix;
  bool isSuffix;
  bool isEnabled;
  bool obscureText;
  Widget icon;
  Widget suffixIcon;
  int maxLines;
  Color? hintColor;

  BorderRadius borderRadius;
  VoidCallback? onTap;
  TextInputType? textInputType;
  int? length;
  final ValueChanged<String>? onChanged;
  final InputBorder? inputBorder;

  AppTextField(
      {Key? key,
      this.hint = '',
      this.controller,
      this.onChanged,
      this.inputBorder,
      this.hintColor,
      this.borderRadius = BorderRadius.zero,
      this.isPrefix = false,
      this.isSuffix = false,
      this.isEnabled = true,
      this.onTap,
      this.obscureText = false,
      this.maxLines = 1,
      this.length,
      this.icon = const SizedBox(),
      this.suffixIcon = const SizedBox(),
      this.textInputType = TextInputType.text})
      : super(key: key);

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.isEnabled,
      maxLength: widget.length == null ? null : widget.length,
      style: TextStyle(
        fontSize: 16,
        color: Get.isDarkMode ? AppColors.WHITE_COLOR : AppColors.BLACK,
      ),
      inputFormatters: widget.textInputType == TextInputType.number
          ? <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
            ]
          : null,
      keyboardType: widget.textInputType,
      maxLines: widget.maxLines,
      onTap: widget.onTap,
      obscureText: widget.obscureText,
      autovalidateMode: AutovalidateMode.always,
      cursorColor: AppColors.PRIMARY_COLOR,
      controller: widget.controller,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
          //   contentPadding: widget.contentPadding??EdgeInsets.zero,
          suffixIcon: widget.isSuffix == false ? null : widget.suffixIcon,
          prefixIcon: widget.isPrefix ? widget.icon : null,
          disabledBorder: widget.inputBorder ??
              OutlineInputBorder(
                borderRadius: widget.borderRadius,
                borderSide: BorderSide(color: AppColors.GRAY.withOpacity(.4)),
              ),
          enabledBorder: widget.inputBorder ??
              OutlineInputBorder(
                borderRadius: widget.borderRadius,
                borderSide: BorderSide(color: AppColors.GRAY.withOpacity(.4)),
              ),
          focusedBorder: widget.inputBorder ??
              OutlineInputBorder(
                borderRadius: widget.borderRadius!,
                borderSide:
                    BorderSide(color: AppColors.PRIMARY_COLOR.withOpacity(.6)),
              ),
          filled: true,
          isDense: true,
          fillColor: Colors.transparent,
          hintText: widget.hint,
          hintStyle:  TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: widget.hintColor,
              fontWeight: FontWeight.normal)),
    );
  }
}

class AppTextField2 extends StatefulWidget {
  String hint;
  TextEditingController? controller;
  bool isPrefix;
  bool isSuffix;
  bool isEnabled;
  bool obscureText;
  Widget icon;
  Widget suffixIcon;
  int maxLines;
  BorderRadius borderRadius;
  VoidCallback? onTap;
  TextInputType? textInputType;
  int? length;
  final ValueChanged<String>? onChanged;
  final InputBorder? inputBorder;
  Color fillColor;
  TextStyle? hintStyle;
  InputDecoration? decoration;
  EdgeInsetsGeometry? contentPadding;

  AppTextField2(
      {Key? key,
      this.hint = '',
      this.controller,
      this.decoration,
      this.contentPadding,
      this.hintStyle,
      this.fillColor = Colors.transparent,
      this.onChanged,
      this.inputBorder,
      this.borderRadius = BorderRadius.zero,
      this.isPrefix = false,
      this.isSuffix = false,
      this.isEnabled = true,
      this.onTap,
      this.obscureText = false,
      this.maxLines = 1,
      this.length,
      this.icon = const SizedBox(),
      this.suffixIcon = const SizedBox(),
      this.textInputType = TextInputType.text})
      : super(key: key);

  @override
  State<AppTextField2> createState() => _AppTextFiel2dState();
}

class _AppTextFiel2dState extends State<AppTextField2> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.isEnabled,
      maxLength: widget.length == null ? null : widget.length,
      style: TextStyle(
        fontSize: 16,
        color: Get.isDarkMode ? AppColors.WHITE_COLOR : AppColors.BLACK,
      ),
      inputFormatters: widget.textInputType == TextInputType.number
          ? <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
            ]
          : null,
      keyboardType: widget.textInputType,
      maxLines: widget.maxLines,
      onTap: widget.onTap,
      obscureText: widget.obscureText,
      autovalidateMode: AutovalidateMode.always,
      cursorColor: AppColors.PRIMARY_COLOR,
      controller: widget.controller,
      onChanged: widget.onChanged,
      decoration: widget.decoration ??
          InputDecoration(
              contentPadding: widget.contentPadding ?? EdgeInsets.zero,
              suffixIcon: widget.isSuffix == false ? null : widget.suffixIcon,
              prefixIcon: widget.isPrefix ? widget.icon : null,
              disabledBorder: widget.inputBorder ??
                  OutlineInputBorder(
                    borderRadius: widget.borderRadius,
                    borderSide:
                        BorderSide(color: AppColors.GRAY.withOpacity(.4)),
                  ),
              enabledBorder: widget.inputBorder ??
                  OutlineInputBorder(
                    borderRadius: widget.borderRadius,
                    borderSide:
                        BorderSide(color: AppColors.GRAY.withOpacity(.4)),
                  ),
              focusedBorder: widget.inputBorder ??
                  OutlineInputBorder(
                    borderRadius: widget.borderRadius!,
                    borderSide: BorderSide(
                        color: AppColors.PRIMARY_COLOR.withOpacity(.6)),
                  ),
              filled: true,
              isDense: true,
              fillColor: widget.fillColor,
              hintText: widget.hint,
              hintStyle: widget.hintStyle ??
                  const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.normal)),
    );
  }
}
