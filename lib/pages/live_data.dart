import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../utils/device.dart';

class LivePage extends StatefulWidget {
  const LivePage({super.key});

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  Timer? _timer;
  bool graphDisplayed = false;
  late int deviceCount;
  final _devices = <String>[];
  var _pressureData = <List<_SensorData>>[];
  var _tempData = <List<_SensorData>>[];

  @override
  Widget build(BuildContext context) {
    if (!graphDisplayed) {
      _getData();
      graphDisplayed = true;
    }
    _timer = Timer(const Duration(seconds: 2), () {
      setState(() {
        FireBase.fetchData();
        _getData();
      });
    });

    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Text(
              "Live Data",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            splineWidget("Pressure", _pressureData),
            splineWidget("Temperature", _tempData),
          ],
        ),
      ),
    );
  }

  SfCartesianChart splineWidget(String dataType, List<List<_SensorData>> data) {
    return SfCartesianChart(
      title: ChartTitle(
        text: "$dataType over Time",
        alignment: ChartAlignment.center,
      ),
      primaryXAxis: DateTimeAxis(
        title: const AxisTitle(text: "TimeStamp"),
        maximum: DateTime.now(),
      ),
      primaryYAxis: getXAxis(dataType),
      legend: const Legend(isVisible: true),
      series: <CartesianSeries>[
        for (var i = 0; i < deviceCount; i++)
          FastLineSeries<_SensorData, DateTime>(
            dataSource: data[i],
            legendItemText: "Device: ${_devices[i]}",
            xValueMapper: (_SensorData datum, _) => datum.timestamp,
            yValueMapper: (_SensorData datum, _) => datum.value,
          ),
      ],
    );
  }

  NumericAxis getXAxis(String dataType) {
    double? min, max;
    String format;

    if (dataType == "Temperature") {
      min = -1;
      max = 16;
      format = "{value}°C";
    } else if (dataType == "Pressure") {
      min = 990;
      max = 1020;
      format = "{value}hPa";
    } else {
      throw UnimplementedError("$dataType unkown");
    }

    return NumericAxis(
      title: AxisTitle(text: dataType),
      minimum: min,
      maximum: max,
      labelFormat: format,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _devices.clear();
    _pressureData.clear();
    _tempData.clear();
    graphDisplayed = false;
    super.dispose();
  }

  void _getData() {
    final Map<String, dynamic> data = jsonDecode(FireBase.sensorDevices);
    deviceCount = data.keys.length;

    _pressureData = [for (var i = 0; i < deviceCount; i++) <_SensorData>[]];
    _tempData = [for (var i = 0; i < deviceCount; i++) <_SensorData>[]];

    int deviceIdx = 0;
    data.forEach((String devID, dynamic value) {
      _devices.add(devID);
      value.forEach((String timestamp, dynamic data) {
        double pressure = data["pressure"].toDouble();
        double temperature = data["temperature"].toDouble();

        _pressureData[deviceIdx]
            .add(_SensorData(pressure, DateTime.parse(timestamp)));

        _tempData[deviceIdx]
            .add(_SensorData(temperature, DateTime.parse(timestamp)));
      });

      deviceIdx++;
    });

    _timer?.cancel();
  }
}

class _SensorData {
  _SensorData(this.value, this.timestamp);
  final double value;
  final DateTime timestamp;
}
