import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../utils/app_imports/app_imports.dart';

enum APIMethod { get, post, put, patch, delete }

class ApiManager extends GetConnect {
  Future<bool> internetConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    }
    return false;
  }

  Future<dynamic> requestAPi(String endPoint,
      {String baseUrl = ApiConstant.baseUrl,
      APIMethod method = APIMethod.post,
      Map? data,
      bool isAuthenticated = true,
      dio.FormData? multiPartData,
      String? bearerToken,
      bool isMultiPart = false}) async {
    debugPrint('requestAPi $bearerToken');

    var isInternet = await internetConnectivity();

    debugPrint('requestAPi $isInternet');
    if (isInternet) {
      final url = baseUrl + endPoint;
      String userRawData = storageBox.read(StorageConstants.authToken) ?? '';
      var loggedInData;
      if (userRawData != '') {
        loggedInData = userRawData;
        debugPrint("*******************************************");
        debugPrint("Header : ");
        debugPrint('${loggedInData}');
      }

      // final headers = {
      //   'Content-Type': 'application/json',
      //   'Authorization': GetStorage().read('userData') == null
      //       ? ''
      //       : 'Bearer ${profile['remember_token']}'
      //   // 'Authorization': 'Bearer \$2y\$10\$EFOzbGPbHcf4dm.e6tmwZuTqiKb5azVGPWKCrSB.aVUZqNF2yU4g.'
      // };

      debugPrint("*******************************************");
      debugPrint("URL : ");
      debugPrint(url);
      // debugPrint("*******************************************");
      // debugPrint("Header : ");
      // debugPrint('${loggedInData['data']['token']}');
      debugPrint("*******************************************");
      debugPrint("Data : ");
      debugPrint("${isMultiPart ? multiPartData : data}");
      debugPrint("*******************************************");
      dio.Dio().options.headers['content-Type'] = 'application/json';
      var options = Options(
          headers: {
            "Content-Type": isMultiPart
                ? "multipart/form-data; boundary=<calculated when request is sent>"
                : "application/json",
            "Accept": "application/json",
            'X-localization': 'locale'.tr,
            "Authorization": bearerToken != null
                ? "Bearer $bearerToken"
                : (loggedInData == null ? "" : "Bearer $loggedInData"),
          },
          validateStatus: ((status) {
            return status! <= 500;
          }));

      var response;
      try {
        switch (method) {
          case APIMethod.get:
            response = await dio.Dio().get(url, options: options);
            debugPrint('this is response $endPoint $response');
            break;
          case APIMethod.post:
            response = await dio.Dio().post(url,
                data: isMultiPart ? multiPartData : data, options: options);
            debugPrint('this is response $endPoint $response');
            break;
          case APIMethod.put:
            response = await dio.Dio().put(url,
                data: isMultiPart ? multiPartData : data, options: options);
            debugPrint('this is response $endPoint $response');
            break;
          case APIMethod.patch:
            response = await dio.Dio().patch(url,
                data: isMultiPart ? multiPartData : data, options: options);
            debugPrint('this is response $endPoint $response');
            break;
          case APIMethod.delete:
            response = await dio.Dio().delete(url,
                data: isMultiPart ? multiPartData : data, options: options);
            debugPrint('this is response $endPoint $response');
            break;
        }
        print('response in API manager $response');
        if (response != null) {
          return response.toString();
          // return _handleResponse(response);
        }
        // return _handleResponse(response);
      } on DioError catch (e) {
        // _handleResponse(response);
        appToastView(title: e.message.toString());
      } catch (e) {
        // appToastView(title: e.toString());

        appToastView(title: e.toString());
        debugPrint('ApiManager - catch - $e');
      }
    } else {
      appToastView(title: 'noInternetConnection'.tr);
    } // return "Connection Error..!!";
  }

  String _handleResponse(var response) {
    int statusCode = response.statusCode;
    bool isSuccessful = statusCode >= 200 && statusCode < 300;
    String error = '';
    if (!isSuccessful) {
      switch (statusCode) {
        case HttpStatus.movedPermanently:
        case HttpStatus.movedTemporarily:
          error =
              "The endpoint to this API has been changed, please consider to update it.";
          break;
        case HttpStatus.badRequest:
          error =
              "Please check your request and make sure you are posting a valid data body.";
          break;
        case HttpStatus.unauthorized:
          error = "This API needs to be authenticated with a Bearer token.";
          break;
        case HttpStatus.forbidden:
          error = "You are not allowed to call this API.";
          break;
        case HttpStatus.unprocessableEntity:
          error = "Provided credentials are not valid.";
          break;
        case HttpStatus.tooManyRequests:
          error =
              "You are requesting the APIs too often, please don't call the API(s) unnecessarily";
          break;
        case HttpStatus.internalServerError:
        case HttpStatus.badGateway:
        case HttpStatus.serviceUnavailable:
          error = "Server is not responding, please try again later!";
          break;
        default:
          error = "Something went wrong, please try again later!";
      }
    }
    return error;
  }
}
