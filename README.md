
# Smart Campus
A Flutter-based mobile application that helps students manage their academic schedules, stay updated with campus announcements, and access useful campus information.
## Features
* **Authentication**: Registration, login, logout
* **Home**: Personalized welcome campus announcements
* **Schedule**: Add, edit, delete, and organize classes
* **Weather**: Current weather infortmation for Alexandria
* **Profile**: Edit student information and profile picture
* **Theme**: Light and dark mode
## Screenshots

### Login
![Login](screenshots/login.jpeg)

### Home
![Home](screenshots/home.jpeg)

### Schedule
![Schedule](screenshots/schedule.jpeg)

### Weather
![Weather](screenshots/weather.jpeg)

### Profile
![Profile](screenshots/profile.jpeg)

### Dark Mode
![Dark Mode](screenshots/dark_mode.jpeg)

## Technologies Used
| Technology |          Usage                    |
| ---------- | ----------------------------------|
| Flutter                  |  Mobile development |
|Dart	                   |Programming language |
| Firebase Authentication  |	User authentication|
|Cloud Firestore	       |Student profiles      |
|Firebase Realtime Database	|Announcements        |
|Hive	                    |Local schedule storage|
|SharedPreferences	        |Theme preferences     |
|Open-Meteo                 | API	Weather information
## Project Structure

```
smart_campus/
├── android/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── models/
│   │   ├── class_item.dart
│   │   ├── class_item.g.dart
│   │   └── weather.dart
│   ├── screens/
│   │   ├── auth_screen.dart
│   │   ├── home_screen.dart
│   │   ├── schedule_screen.dart
│   │   ├── weather_screen.dart
│   │   └── profile_screen.dart
│   └── services/
│       ├── profile_service.dart
│       └── weather_service.dart
├── firebase.json
├── firestore.rules
├── database.rules.json
├── pubspec.yaml
└── README.md
```
## Installation and Setup
### 1. Prerequisites
* Git
* Flutter SDK 
* Android Studio
* Dart ^3.14.2
### 2. Clone the Repository 
Open CMD or PowerShell and execute:
```
git clone https://github.com/mohanadmuhyi/smart_campus_app.git
```
Navigate to the project directory:
```
cd smart_campus_app
```
### 3. Install dependencies
```
flutter pub get
```


### 4. Check connected devices
```
flutter devices
```
### 5. Run the application
```
flutter run
```

## Team Members

| # | Team Member Name | Student ID |
|---|------------------|------------|
| 1 | Habiba Mohamed | 23010075 |
| 2 | Mohannad Mohie | 23011570 |
| 3 | Noureen Khaled | 23012034 |
| 4 | Raneem Mohamed | 23010148 |
| 5 | Solange Saïd | 23010031 |






