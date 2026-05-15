import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 30),
            _textCard(introMessage),
            SizedBox(height: 30),
            _textCard(airQualityMsg),
          ],
        ),
      ),
    );
  }

  Card _textCard(String msg) {
    return Card(
      color: Colors.deepOrangeAccent,
      child: Padding(
        padding: EdgeInsets.only(left: 10, right: 10, top: 5, bottom: 20),
        child: Text(
          msg,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  String get introMessage =>
      "Ambient air pressure and temperature can provide valuable insights into traffic and crowd density. For instance, higher temperatures or changes in air pressure could be interpreted as an increase in activity, such as more people or vehicles gathering in a specific area, especially in outdoor settings like streets, parks, or stadiums. By analyzing these environmental variables in real-time, cities can gain better visibility into traffic flow and crowd sizes, enabling more effective crowd management and transportation planning.";

  String get airQualityMsg =>
      "Crowdsourcing air pressure and temperature data from smartphone sensors creates a low-cost way to monitor air density and air quality. By collecting data from many users, it provides detailed, real-time insights into weather changes and pollution levels, helping with urban planning, climate studies, and health monitoring.";
}
