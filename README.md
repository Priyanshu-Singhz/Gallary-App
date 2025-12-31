# iOS Gallery App

A clean, interview-ready iOS gallery app with Google Sign-In, offline caching, and Core Data integration.

## Features

- **Google Authentication**: Secure login with Google Sign-In
- **Image Gallery**: Browse images with pagination and pull-to-refresh
- **Offline Support**: Core Data caching for offline viewing
- **Profile Screen**: User profile with sign-out functionality
- **Clean Architecture**: MVVM pattern with Combine framework

## Architecture

- **MVVM**: Clean separation with ViewModels and data binding
- **Repository Pattern**: Unified data access for network and local storage
- **Combine**: Reactive programming for UI updates
- **Core Data**: Local image caching and offline support

## Project Structure

```
DemoApp/
├── Core/
│   ├── Auth/           # Authentication (AuthManager)
│   ├── Database/       # Core Data (CoreDataManager)
│   ├── Network/        # API client (NetworkManager)
│   └── Utilities/      # Shared utilities and constants
├── Features/
│   ├── Login/          # Login screen with Google Sign-In
│   ├── Gallery/        # Image gallery with collection view
│   └── Profile/        # User profile and logout
└── Models/             # Data models (UserModel, ImageModel)
```

## Setup

1. **API Configuration**: Update `UnsplashAPIKey` in `Info.plist`
2. **Google Sign-In**: Configure `GoogleService-Info.plist` (included)
3. **Build**: Open `DemoApp.xcworkspace` and run

## Key Components

- **AuthManager**: Handles login state and user persistence
- **ImageRepository**: Manages online/offline image fetching
- **ImageCache**: Memory caching with NSCache
- **CoreDataManager**: Local storage for offline support

## Requirements

- iOS 13.0+
- Xcode 12.0+
- Swift Package Manager dependencies (GoogleSignIn)

## Interview Focus

This project demonstrates:
- Clean iOS architecture patterns
- Offline-first data strategy
- Reactive programming with Combine
- Protocol-oriented design
- Memory management best practices# Gallary-App
