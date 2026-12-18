#  # Wien E-Charge

**An iOS Application for Finding Electric Vehicle Charging Stations in Vienna**

## Overview

Wien E-Charge is an iOS application developed using SwiftUI. It retrieves electric vehicle charging station data from the City of Vienna and presents the stations in a searchable list and an interactive map.

## Features

- Retrieve charging station data from the Vienna Open Data API.
- Display charging stations in a searchable list.
- View station details, including address, operator and charging point ID.
- Display charging stations on an interactive map.
- Group nearby map annotations using clustering.
- Display the user's current location.
- Calculate and display distances to charging stations.
- Sort stations by distance.
- Save and remove favourite charging stations.
- Store favourites locally using UserDefaults.
- Handle network errors and refresh station data.

## Data Source

The application uses the following API:

https://datenkarte.at/api/data/stadt-wien/e-ladestationen

The API provides GeoJSON data containing charging station locations and their available properties.

## Technologies

- Swift
- SwiftUI
- MapKit
- CoreLocation
- URLSession
- JSONDecoder
- UserDefaults
- Git and GitHub

## Project Structure

The project is organised into the following main components:

- `POI.swift` – Data models for the GeoJSON response and charging stations.
- `APIService.swift` – API communication and JSON decoding.
- `ContentView.swift` – Main interface, station list, search and navigation.
- `ChargingStationsMapView.swift` – Interactive map and annotation clustering.
- `Stationdetailview.swift` – Charging station detail screen.
- `LocationManager.swift` – User location and location permissions.
- `FavoritesManager.swift` – Favourite station management and local persistence.

## Requirements

- macOS
- Xcode
- iOS Simulator or a compatible iPhone

## How to Run

1. Clone or download this repository.
2. Open `Wien-E-Charge.xcodeproj` in Xcode.
3. Select an iOS Simulator or connected iPhone.
4. Build and run the application.

An internet connection is required to retrieve charging station data from the API. Location access is required for user-location and distance features.

## Author

Developed as a university project at FH Technikum Wien.

## License

This project was developed for educational purposes.
