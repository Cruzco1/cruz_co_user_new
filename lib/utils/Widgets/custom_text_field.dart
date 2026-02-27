import 'package:truck_dropp/utils/app_imports/app_imports.dart';

Widget inPutTextField({
  required BuildContext? context,
  EdgeInsetsGeometry? padding,
  bool? obscureText,
  bool? readOnly,
  String? initialValue,
  String? hintText,
  TextEditingController? controller,
  FocusNode? focusNode,
  Function? onFieldSubmitted,
  Function? onChanged,
  Function? validator,
  Function? onSaved,
  int? maxLines,
  TextStyle? style,
  TextInputType? keyboardType,
  Color? cursorColor,
  InputBorder? border,
  Widget? prefixIcon,
  Widget? surffixIcons,
}) {
  return Padding(
    padding: const EdgeInsets.only(top: 4.0),
    child: TextFormField(
      obscureText: obscureText ?? false,
      readOnly: readOnly ?? false,
      keyboardType: keyboardType,
      maxLines: maxLines ?? 1,
      initialValue: initialValue,
      controller: controller,
      focusNode: focusNode,
      cursorColor: cursorColor,
      textAlign: TextAlign.left,
      style: style ?? TextStyle(),
      decoration: InputDecoration(
          prefixIcon: prefixIcon,
          suffixIcon: surffixIcons,
          border: border,
          fillColor: AppColors.TRANSPARENT_COLOR,
          hintText: hintText,
          hintStyle: TextStyle(
              fontFamily: 'Nunito',
              color: AppColors.GRAY.withOpacity(0.7),
              fontSize: AppDimensions.FONT_SIZE_16),
          focusedBorder: readOnly == true
              ? UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.GRAY,
                  ),
                )
              : const UnderlineInputBorder(borderSide: BorderSide.none)
          // UnderlineInputBorder(
          //     borderSide: BorderSide(
          //       color: AppColors.PRIMARY_COLOR.withOpacity(0.7),
          //       width: 2
          //       ,
          //     ),
          // )
          ),
      onFieldSubmitted:
          onFieldSubmitted != null ? (_) => onFieldSubmitted : null,
      onChanged: onChanged != null ? (value) => onChanged(value) : null,
      validator: validator != null ? (value) => validator(value) : null,
      onSaved: onSaved != null ? (value) => onSaved(value) : null,
    ),
  );
}
