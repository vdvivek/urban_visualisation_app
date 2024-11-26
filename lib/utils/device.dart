import 'package:http/http.dart' as http;

class FireBase {
  static String sensorDevices = "{}";

  static void fetchData() async {
    var queryParams = Uri(queryParameters: {
      "limitToLast": "100",
      "orderBy": "\"timestamp\"",
    }).query;

    var response = await http.get(Uri.parse(
        'https://sensor-data-b0967-default-rtdb.europe-west1.firebasedatabase.app/Sensors.json'));

    if (response.statusCode == 200) {
      sensorDevices = response.body;
    }
  }
}
