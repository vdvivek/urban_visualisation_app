import 'dart:convert';

import 'package:http/http.dart' as http;

class SensorData {
  SensorData(this.pressure, this.temperature, this.latitude, this.longitude,
      this.timestamp);
  double pressure;
  double temperature;
  double latitude;
  double longitude;
  DateTime timestamp;
}

class FireBase {
  static String sensorDevices = "{}";
  static var devices = <String>[];
  static var deviceData = <List<SensorData>>[];

  
  static String baseURL =
      "<firebase realtime db location>";

  static void fetchDevices() async {
    var queryParams = Uri(queryParameters: {"shallow": "true"}).query;
    var response = await http.get(Uri.parse("$baseURL.json?$queryParams"));

    if (response.statusCode == 200) {
      Map<String, dynamic> devicesJson = jsonDecode(response.body);
      devices = devicesJson.keys.toList();
      if (deviceData.length != devices.length) {
        deviceData = [for (var i = 0; i < devices.length; i++) <SensorData>[]];
      }
    }
  }

  static void fetchDeviceData(int deviceIdx) async {
    if (deviceIdx >= devices.length) {
      return;
    }

    var queryParams = Uri(queryParameters: {
      "limitToLast": "100",
      "orderBy": "\"timestamp\"",
    }).query;

    var endpoint =
        Uri.parse("$baseURL/${devices[deviceIdx]}.json?$queryParams");

    var response = await http.get(endpoint);

    if (response.statusCode == 200) {
      Map<String, dynamic> deviceDataJson = jsonDecode(response.body);

      deviceDataJson.forEach((key, value) {
        var sensorData = SensorData(
            value["pressure"].toDouble(),
            value["temperature"].toDouble(),
            value["latitude"].toDouble(),
            value["longitude"].toDouble(),
            DateTime.parse(key));
        if (!deviceData[deviceIdx].contains(sensorData)) {
          deviceData[deviceIdx].add(sensorData);
        }
      });
    }
  }

  @Deprecated("Use fetchDevices and fetchDeviceData")
  static void fetchData() async {
    var queryParams = Uri(queryParameters: {
      "limitToLast": "100",
      "orderBy": "\"timestamp\"",
    }).query;

    var endpoint = Uri.parse("$baseURL.json?$queryParams");

    var response = await http.get(endpoint);

    // if (devices.isEmpty) {
    //   fetchDevices();
    // }

    // for (var i = 0; i < devices.length; i++) {
    //   fetchDeviceData(i);
    // }

    if (response.statusCode == 200) {
      sensorDevices = response.body;
    } else {}
  }
}
