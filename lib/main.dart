import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';

import 'package:visualization/pages/analysis.dart';
import 'package:visualization/pages/home_page.dart';
import 'package:visualization/pages/live_data.dart';

void main() {
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  var _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomePage(),
    LivePage(),
    AnalysisPage(),
  ];

  void navItemClicked(int value) {
    setState(() {
      _selectedIndex = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Visualization',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            "Sensor Data Visualisation",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.black,
          foregroundColor: Theme.of(context).primaryColor,
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
              (Set<WidgetState> states) => states.contains(WidgetState.selected)
                  ? const TextStyle(color: Colors.deepOrange)
                  : const TextStyle(color: Colors.black),
            ),
          ),
          child: NavigationBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              indicatorColor: Colors.orangeAccent,
              selectedIndex: _selectedIndex,
              onDestinationSelected: navItemClicked,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: "Home"),
                NavigationDestination(
                    icon: Icon(Icons.sensors_sharp), label: "Live"),
                NavigationDestination(
                    icon: Icon(Icons.analytics), label: "Analysis"),
              ]),
        ),
      ),
    );
  }
}
