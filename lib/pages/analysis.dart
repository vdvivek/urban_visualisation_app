import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../utils/device.dart';

class AnalysisPage extends StatefulWidget {
  const AnalysisPage({super.key});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  Timer? _timer;
  bool graphDisplayed = false;
  int graphCount = 2;
  late int deviceCount;
  final _devices = <String>[];
  var _graphData = <List<GraphData>>[];

  @override
  Widget build(BuildContext context) {
    if (!graphDisplayed) {
      _getGraphData();
      graphDisplayed = true;
    }
    _timer = Timer(const Duration(seconds: 2), () {
      setState(() {
        FireBase.fetchData();
        _getGraphData();
      });
    });

    return Center(
      child: Column(
        children: [
          const Text(
            "Analysis",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          scatterPlot()
        ],
      ),
    );
  }

  SfCartesianChart scatterPlot() {
    double lowestTemp = 100;
    double highestTemp = 0;
    double lowestPressure = 1100;
    double highestPressure = 900;

    for (var element in _graphData) {
      for (var graphData in element) {
        lowestPressure = (graphData.pressure < lowestPressure)
            ? graphData.pressure
            : lowestPressure;

        highestPressure = (graphData.pressure > highestPressure)
            ? graphData.pressure
            : lowestPressure;

        lowestTemp = (graphData.temperature < lowestTemp)
            ? graphData.temperature
            : lowestTemp;

        highestTemp = (graphData.temperature > highestTemp)
            ? graphData.temperature
            : lowestTemp;
      }
    }

    return SfCartesianChart(
      title: const ChartTitle(text: "Temperature vs Pressure"),
      plotAreaBorderWidth: 0,
      primaryXAxis: NumericAxis(
        majorTickLines: const MajorTickLines(width: 1),
        title: const AxisTitle(text: "Temperature"),
        labelFormat: "{value}°C",
        minorTicksPerInterval: 1,
        minimum: (lowestTemp - 1).roundToDouble(),
        maximum: (highestTemp + 1).ceilToDouble(),
      ),
      legend: const Legend(isVisible: true),
      primaryYAxis: NumericAxis(
        majorTickLines: const MajorTickLines(color: Colors.transparent),
        title: const AxisTitle(text: "Pressure"),
        labelFormat: "{value} hPa",
        minimum: (lowestPressure - 1).roundToDouble(),
        maximum: (highestPressure + 1).ceilToDouble(),
      ),
      series: <ScatterSeries<GraphData, num>>[
        for (var i = 0; i < deviceCount; i++)
          ScatterSeries<GraphData, num>(
            dataSource: _graphData[i],
            legendItemText: "Device: ${_devices[i]}",
            xValueMapper: (GraphData datum, _) => datum.temperature,
            yValueMapper: (GraphData datum, _) => datum.pressure,
          ),
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _graphData.clear();
    graphDisplayed = false;
    super.dispose();
  }

  void _getGraphData() {
    final Map<String, dynamic> data = jsonDecode(FireBase.sensorDevices);
    deviceCount = data.keys.length;
    _graphData = [for (var i = 0; i < deviceCount; i++) <GraphData>[]];

    int deviceIdx = 0;
    data.forEach((String devID, dynamic value) {
      _devices.add(devID);
      value.forEach((String timestamp, dynamic data) {
        double pressure = data["pressure"].toDouble();
        double temperature = data["temperature"].toDouble();

        _graphData[deviceIdx].add(GraphData(pressure, temperature));
      });

      deviceIdx++;
    });

    _timer?.cancel();
  }
}

class GraphData {
  GraphData(this.pressure, this.temperature);
  final double pressure;
  final double temperature;
}
