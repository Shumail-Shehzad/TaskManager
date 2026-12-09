# TaskManager iOS App

TaskManager is a simple and user-friendly iOS application
that helps users organize and manage their daily tasks.

Built using Swift, UIKit, Storyboard, and MVC architecture.

## Features

- Add new tasks
- Edit existing tasks
- Delete tasks using swipe actions
- Mark tasks as completed or pending
- Search tasks by name
- Filter tasks by All, Pending, and Completed
- Display task count
- Save tasks locally using UserDefaults
- Dynamic empty state messages
- Light and Dark Mode support
- Adaptive layout for different iPhone screen sizes
- Custom app icon

## Technologies Used

| Technology | Purpose |
|------------|---------|
| Swift | Programming language |
| UIKit | User interface |
| Storyboard | Screen design |
| Auto Layout | Adaptive layout |
| MVC | Application architecture |
| UserDefaults | Local data storage |
| Codable | Data encoding and decoding |
| UITableView | Task list |
| UISearchBar | Task searching |
| UISegmentedControl | Task filtering |
| UIAlertController | Add and edit tasks |
| SF Symbols | System icons |

## Project Structure

```text
TaskManager/
├── Controllers/
│   └── ViewController.swift
├── Model/
│   └── TaskModel.swift
├── Storage/
│   └── TaskStorage.swift
├── View/
│   └── Base.lproj/
│       ├── Main.storyboard
│       └── LaunchScreen.storyboard
├── Resources/
│   ├── Assets.xcassets/
│   ├── AppDelegate.swift
│   └── SceneDelegate.swift
└── Info.plist
```

## How to Run

1. Download or clone this repository.
2. Open TaskManager.xcodeproj in Xcode.
3. Select an iPhone simulator or a physical iPhone.
4. Build and run the application using Command + R.

## Development Environment

- Xcode 26
- Swift
- UIKit
- macOS

## Testing

The application has been manually tested for:

- Task creation, editing, and deletion
- Task completion and pending status
- Search and filtering
- Local data persistence
- Input validation
- Light and Dark Mode
- Different iPhone screen sizes

## Learning Objectives

This project demonstrates practical iOS development skills,
including MVC architecture, local data persistence,
table views, delegates, swipe actions, Auto Layout,
and user interface development.

## Developer

**Shumail Shehzad**

- GitHub: https://github.com/Shumail-Shehzad
- LinkedIn: https://www.linkedin.com/in/shumail-shehzad-154942417/

## Project Status

Completed - iOS Portfolio Project

## Screenshots

| Main Task List | Add Task |
| :---: | :---: |
| <img src="Screenshots/01-main-tasks.png" width="250"> | <img src="Screenshots/02-add-task.png" width="250"> |

| Completed Tasks | Search Tasks |
| :---: | :---: |
| <img src="Screenshots/03-completed-tasks.png" width="250"> | <img src="Screenshots/04-search-tasks.png" width="250"> |
