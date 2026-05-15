# Urban Visualisation App

A Flutter companion app for the [Urban Sensor App](https://github.com/vdvivek/urban_sensor_app) that fetches and visualises sensor data collected from Android devices in the field.

## Overview

While the Urban Sensor App collects pressure, temperature, and GPS readings from Android devices and uploads them to Firebase, this app provides the viewing side — pulling that data and rendering it as interactive charts per device. It is designed to run on any Flutter-supported platform (Android, iOS, desktop, web).

## Features

- Fetches sensor data per device from the Firebase backend
- Displays readings (pressure, temperature, location) as interactive charts
- Supports multiple devices with per-device data views
- Background data refresh via Workmanager
- State management with Provider

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Dart |
| Framework | Flutter (SDK ^3.5.4) |
| Charts | Syncfusion Flutter Charts ^27.2.3 |
| State Management | Provider ^6.0.0 |
| HTTP Client | http ^1.2.2 |
| Background Tasks | Workmanager ^0.5.2 |
| Backend | Firebase (shared with Urban Sensor App) |

## Related Repository

This app is the visualisation companion to the **Urban Sensor App**:
[https://github.com/vdvivek/urban_sensor_app](https://github.com/vdvivek/urban_sensor_app)

Both apps share the same Firebase project and data schema.

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ^3.5.4
- Dart SDK ^3.5.4
- A configured Firebase project (the same one used by the sensor app)

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/vdvivek/urban_visualisation_app.git
   cd urban_visualisation_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   Ensure the Firebase backend URL in `lib/firebase.dart` points to your active Firebase project. The legacy Realtime Database integration has been deprecated — confirm the current data source is set correctly before running.

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
urban_visualisation_app/
├── lib/                  # Dart source files
├── test/                 # Unit and widget tests
├── pubspec.yaml          # Dependencies and project metadata
├── pubspec.lock          # Locked dependency versions
└── analysis_options.yaml # Lint rules
```

## Notes

- A valid Firebase configuration is required at runtime; without it the app will not fetch any data.

## Contributing

Pull requests are welcome. For significant changes, please open an issue first.

## License

This project is currently unlicensed. Contact the repository owner for usage terms.