// ignore_for_file: prefer_const_constructors, must_be_immutable

import 'package:truck_dropp/Utils/app_imports/app_imports.dart';

Widget AppText(
    {required String text,
    double size = AppDimensions.FONT_SIZE_16,
    TextDecoration underLine = TextDecoration.none,
    TextAlign textAlign = TextAlign.left,
    FontWeight fontWeight = FontWeight.w400,
    String fontFamily = "Nunito",
    FontStyle fontStyle = FontStyle.normal,
    int? maxLines,
    TextOverflow? overflow,
    Color? color,
    TextStyle? style}) {
  return color == null
      ? Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          style: style ??
              GoogleFonts.roboto(
                  fontSize: size,
                  decoration: underLine,
                  fontWeight: fontWeight,
                  fontStyle: fontStyle,
                  color: color),
        )
      : Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          style: style ??
              GoogleFonts.roboto(
                  fontSize: size,
                  decoration: underLine,
                  fontWeight: fontWeight,
                  fontStyle: fontStyle,
                  color: color),
        );
}

class HyperTxt extends StatelessWidget {
  String text = '';
  double? size;
  Color? color;
  TextAlign? align = TextAlign.center;
  bool? bold = false;
  Function? onTap;

  HyperTxt({
    Key? key,
    required this.onTap,
    required this.text,
    this.bold,
    this.align,
    this.size,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        overflow: TextOverflow.fade,
        textAlign: align,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold == true ? FontWeight.w800 : FontWeight.w200,
        ),
      ),
    );
  }
}

class MultiTxt extends StatelessWidget {
  String firstText;
  String? secondText;
  Color firstColor;
  String firstTextfontFamily;
  String secondTextfontFamily;

  MultiTxt({
    Key? key,
    required this.firstText,
    this.secondText,
    this.firstTextfontFamily = "Light Grold",
    this.secondTextfontFamily = "Light Grold",
    this.firstColor = Colors.black,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: firstText,
            style: TextStyle(
                color: firstColor,
                fontSize: 15,
                fontFamily: firstTextfontFamily),
          ),
          TextSpan(
            text: secondText,
            style: TextStyle(
                fontSize: 15,
                color: AppColors.BLACK,
                fontFamily: secondTextfontFamily),
          ),
        ],
      ),
    );
  }
}
