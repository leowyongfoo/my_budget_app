import 'dart:io';

import 'package:dio/dio.dart';

class Http {
  final dio = Dio();
  final baseUrl = "https://api.bnm.gov.my/public";

  getExcangeRate() async {
    try{
      Response response = await dio.get(
        '$baseUrl/exchange-rate',
        options: Options(
          headers: {
            HttpHeaders.acceptHeader : 'application/vnd.BNM.API.v1+json',
          },
        ),
        onReceiveProgress: (count, total) {
          print('count: $count');
          print('total: $total');
        },
      );
      print(response.statusCode);
      //print(response.data.toString());
      print(response.data);
    }catch(e, s){
      print('Error: $e, stacktrace: $s');
    }
  }
}