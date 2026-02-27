// ignore_for_file: avoid_print, prefer_adjacent_string_concatenation

import 'dart:ui' as ui;

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_imports/app_imports.dart';
import 'constants/app_constants.dart';

const int imageQualityCompress = 50;

class HelperFunctions {
  String getTimeWithAmPm({DateTime? date}) {
    debugPrint('date to format $date');
    return DateFormat('hh:mm a').format(date ?? DateTime.now());
  }

  String getDateWithMonthName({DateTime? date}) {
    return DateFormat.yMMMMd().format(date ?? DateTime.now());
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  static String getImageUrl(String image) {
    return '${ApiConstant.imageBaseUrl}$image';
  }

  // static launchUrl(String url) async {
  //   await launch(url);
  // }

  // Function to launch the URL
  static void launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  String timeAgo(DateTime d) {
    Duration diff = DateTime.now().difference(d);
    if (diff.inDays > 365) {
      return "${(diff.inDays / 365).floor()} ${(diff.inDays / 365).floor() == 1 ? "year" : "years"} ago";
    }
    if (diff.inDays > 30) {
      return "${(diff.inDays / 30).floor()} ${(diff.inDays / 30).floor() == 1 ? "month" : "months"} ago";
    }
    if (diff.inDays > 7) {
      return "${(diff.inDays / 7).floor()} ${(diff.inDays / 7).floor() == 1 ? "week" : "weeks"} ago";
    }
    if (diff.inDays > 0) {
      return "${diff.inDays} ${diff.inDays == 1 ? "day" : "days"} ago";
    }
    if (diff.inHours > 0) {
      return "${diff.inHours} ${diff.inHours == 1 ? "hour" : "hours"} ago";
    }
    if (diff.inMinutes > 0) {
      return "${diff.inMinutes} ${diff.inMinutes == 1 ? "minute" : "minutes"} ago";
    }
    return "just now";
  }

  static String convertToAgo(String dateTime) {
    DateTime input = DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTime);
    Duration diff = DateTime.now().difference(input);

    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
    } else if (diff.inSeconds >= 1) {
      return '${diff.inSeconds} second${diff.inSeconds == 1 ? '' : 's'} ago';
    } else {
      return 'just now';
    }
  }

  static void foo() {
    print("1234");
  }

  static Future<String> phoneNumberFormatter(String phoneNumber) async {
    String newText = '';

    newText = phoneNumber.replaceAllMapped(
        RegExp(r'(\d{1})(\d{3})(\d{3})(\d+)'),
        (Match m) => "${m[1]} (${m[2]}) ${m[3]}-${m[4]}");

    print('phoneNumberFormatter : ${newText}');
    print('$phoneNumberFormatter'.replaceAllMapped(
        RegExp(r'(\d{1})(\d{3})(\d{3})(\d+)'),
        (Match m) => "${m[1]} (${m[2]}) ${m[3]}-${m[4]}"));

    return newText;
  }

  static convertDateTime(
      {String dateString = '31/12/2000 23:59',
      String convertIn = 'EEEE, dd, MMM'}) {
    // var inputFormat = DateFormat('dd/MM/yyyy HH:mm');
    var inputFormat = DateFormat('MM/dd/yyyy');
    var inputDate = inputFormat.parse(dateString); // <-- dd/MM 24H format

    // var outputFormat = DateFormat('MM/dd/yyyy hh:mm a');
    var outputFormat = DateFormat(convertIn);
    var outputDate = outputFormat.format(inputDate);
    print(outputDate);

    return outputDate;
  }

  static String getTimesAgo(String dateTime) {
    DateTime input = DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTime);
    Duration diff = DateTime.now().difference(input);

    debugPrint('getTimesAgo ---- $dateTime');
    debugPrint('getTimesAgo ---- ${diff.inDays}');
    if (diff.inDays <= 7) {
      return '${diff.inDays - 7} day${diff.inDays == 1 ? '' : 's'} to'
          .replaceAll('-', '');
    } else {
      return '';
    }

    if (diff.inDays >= 1) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} to';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} to';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} to';
    } else if (diff.inSeconds >= 1) {
      return '${diff.inSeconds} second${diff.inSeconds == 1 ? '' : 's'} to';
    } else {
      return '';
    }


  }

  static String timeAgoSinceDate(
    String dateString,
  ) {
    DateTime notificationDate =
        DateFormat("yyyy-MM-dd h:mm:ss").parse(dateString);
    // DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").parse(dateString);
    final date2 = DateTime.now();
    final difference = date2.difference(notificationDate);

    if ((difference.inDays / 7).floor() >= 1 &&
        (difference.inDays / 7).floor() < 2) {
      return '1 week ago';
    } else if ((difference.inDays / 7).floor() >= 2 &&
        (difference.inDays / 7).floor() < 3) {
      return '2 weeks ago';
    } else if ((difference.inDays / 7).floor() >= 3 &&
        (difference.inDays / 7).floor() < 4) {
      return '3 weeks ago';
    } else if ((difference.inDays / 7).floor() >= 4) {
      return 'A month ago';
    } else if (difference.inDays >= 2) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays >= 1) {
      return '1 day ago';
    } else if (difference.inHours >= 2) {
      return '${difference.inHours} hours ago';
    } else if (difference.inHours >= 1) {
      return '1 hour ago';
    } else if (difference.inMinutes >= 2) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inMinutes >= 1) {
      return '1 minute ago';
    } else if (difference.inSeconds >= 3) {
      return '${difference.inSeconds} seconds ago';
    } else {
      return 'Just now';
    }
  }

  static String intToTimeLeft(int value) {
    int h, m, s;

    h = value ~/ 3600;

    m = ((value - h * 3600)) ~/ 60;

    s = value - (h * 3600) - (m * 60);

    String result =
        "${h > 9 ? h : '0' + '$h'}:${m > 9 ? m : '0' + '$m'}:${s > 9 ? s : '0' + '$s'}";

    return result;
  }

  static String getFormattedPrice(String price) {
    var returnPrice =
        '${Setup.currencySymbol} ' + double.parse(price).toStringAsFixed(2);

    return returnPrice;
  }

  /// Rating
  String formatRating(int rating) {
    if (rating == 0) return ''; // Return nothing for 0
    if (rating < 1000) return "($rating)"; // Return as is if less than 1000

    double formatted = rating / 1000;
    return formatted >= 10
        ? '(${formatted.toStringAsFixed(0)}k)' // No decimal if >= 10k (e.g., 10k, 11k)
        : '(${formatted.toStringAsFixed(1)}k)'; // One decimal if < 10k (e.g., 1.1k, 1.5k)
  }
}

datewithSlashes(DateTime data) {
  //return DateFormat('yyyy-MM-d HH:mm').format(data);

  return DateFormat('dd/MM/yyyy HH:mm').format(data);
}

localizeMonth(var val) {
  String date = datewithSlashes(val);

  // print("date before: ${date}");
  var month = date.substring(3, 5);

  // print('month in count: ${month}');
  switch (month) {
    case '01':
      month = 'January'.tr;
      break;
    case '02':
      month = 'February'.tr;
      break;
    case '03':
      month = 'March'.tr;
      break;
    case '04':
      month = 'April'.tr;
      break;
    case '05':
      month = 'May'.tr;
      break;
    case '06':
      month = 'June'.tr;
      break;
    case '07':
      month = 'July'.tr;
      break;
    case '08':
      month = 'August'.tr;
      break;
    case '09':
      month = 'september'.tr;
      break;
    case '10':
      month = 'october'.tr;
      break;
    case '11':
      month = 'november'.tr;
      break;
    case '12':
      month = 'december'.tr;
      break;
  }

  //month="${date.substring(0, 2)} "+month+" ${date.substring(6)}";
  month =
      "${(HelperFunctions.convertDateTime(dateString: date)).toString().tr} ${date.substring(0, 2)} " +
          month +
          " •${date.substring(10)}";
  // print("current date: ${month}");
  return month;
}
