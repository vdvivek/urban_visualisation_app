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

    double lowestTemp = 100;
    double highestTemp = 0;
    double avgTemp = 0;

    double lowestPressure = 1100;
    double highestPressure = 900;
    double avgPressure = 0;

    double lowestAirDensity = 1000000;
    double highestAirDensity = 0;
    double avgAirDensity = 0;

    for (var deviceData in _graphData) {
      for (var graphData in deviceData) {
        lowestPressure = (graphData.pressure < lowestPressure)
            ? graphData.pressure
            : lowestPressure;

        highestPressure = (graphData.pressure > highestPressure)
            ? graphData.pressure
            : highestPressure;

        lowestTemp = (graphData.temperature < lowestTemp)
            ? graphData.temperature
            : lowestTemp;

        highestTemp = (graphData.temperature > highestTemp)
            ? graphData.temperature
            : highestTemp;

        var airDensity =
            calculateAirDensity(graphData.pressure, graphData.temperature);

        highestAirDensity =
            (airDensity > highestAirDensity) ? airDensity : highestAirDensity;

        lowestAirDensity =
            (airDensity < lowestAirDensity) ? airDensity : highestAirDensity;

        avgTemp += graphData.temperature;
        avgPressure += graphData.pressure;
        avgAirDensity += airDensity;
      }
    }
    if (_graphData.isNotEmpty) {
      avgPressure = avgPressure / (_graphData.length * _graphData.first.length);
      avgTemp = avgTemp / (_graphData.length * _graphData.first.length);
      avgAirDensity =
          avgAirDensity / (_graphData.length * _graphData.first.length);
    }

    _timer = Timer(const Duration(seconds: 2), () {
      setState(() {
        FireBase.fetchData();
        _getGraphData();
      });
    });

    return SingleChildScrollView(
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            scatterPlot(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      dataCard(highestTemp, lowestTemp, avgTemp, "Temperature"),
                      dataCard(highestPressure, lowestPressure, avgPressure,
                          "Pressure"),
                    ],
                  ),
                  SizedBox(
                    width: 800,
                    child: dataCard(highestAirDensity, lowestAirDensity,
                        avgAirDensity, "Air Density"),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  double calculateAirDensity(double pressureHpa, double temperatureC) {
    const double gasConstant = 287.05;

    double pressurePa = pressureHpa * 100.0;

    double temperatureK = temperatureC + 273.15;

    return pressurePa / (gasConstant * temperatureK);
  }

  Card dataCard(
      double highestTemp, double lowestTemp, double avgTemp, String dataType) {
    String unit;
    if (dataType == "Temperature") {
      unit = "°C";
    } else if (dataType == "Pressure") {
      unit = "hPa";
    } else {
      unit = "kg/m3";
    }
    return Card(
        color: Colors.grey,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                dataType,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  textCard(
                      "Highest $dataType: ${highestTemp.toStringAsFixed(2)}$unit"),
                  textCard(
                      "Lowest $dataType: ${lowestTemp.toStringAsFixed(2)}$unit"),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  textCard(
                      "Average $dataType: ${avgTemp.toStringAsFixed(4)}$unit"),
                ],
              ),
            ],
          ),
        ));
  }

  Card textCard(String value) {
    return Card(
      color: const Color.fromARGB(255, 255, 110, 64),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          value,
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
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
            : highestPressure;

        lowestTemp = (graphData.temperature < lowestTemp)
            ? graphData.temperature
            : lowestTemp;

        highestTemp = (graphData.temperature > highestTemp)
            ? graphData.temperature
            : highestTemp;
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
        minimum: (lowestTemp).floorToDouble(),
        maximum: (highestTemp).ceilToDouble(),
      ),
      legend: const Legend(isVisible: true),
      primaryYAxis: NumericAxis(
        majorTickLines: const MajorTickLines(color: Colors.transparent),
        title: const AxisTitle(text: "Pressure"),
        labelFormat: "{value} hPa",
        minimum: (lowestPressure).floorToDouble(),
        maximum: (highestPressure).ceilToDouble(),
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
