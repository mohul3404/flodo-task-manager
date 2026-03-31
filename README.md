# Flodo AI Flutter Assignment – Task Manager

## Overview

This project is a **Flutter-based Task Management application** built as part of the **Flodo AI Take-Home Assignment (Track B – Mobile Specialist)**.

The application allows users to create, manage, and track tasks with dependency logic, search, filtering, and persistent local storage.

The goal of this assignment was to demonstrate **Flutter development skills, UI design, state management, and local data persistence** without relying on a backend service.

---

# Tech Stack

* **Flutter**
* **Dart**
* **Hive (Local Database)**

Hive is used for fast and lightweight local storage so tasks persist between application restarts.

---

# Features

## Task Management

Users can perform full task management operations:

* Create tasks
* View tasks
* Update task status
* Delete tasks

Each task contains:

* **Title**
* **Description**
* **Due Date**
* **Status**

  * To-Do
  * In Progress
  * Done
* **Blocked By (Task Dependency)**

---

## Task Dependency Logic

Tasks can depend on other tasks.

Example:

Task B can be **blocked by Task A**.

When a task is blocked:

* It appears visually distinct
* It indicates that another task must be completed first

Once the blocking task is marked **Done**, the dependent task becomes actionable.

---

## Search Functionality

Tasks can be searched by title.

The search uses **debounced input (300ms delay)** to improve performance and avoid unnecessary UI updates while typing.

---

## Filtering

Tasks can be filtered by status:

* All Tasks
* To-Do
* In Progress
* Done

This makes it easy to focus on specific task categories.

---

## Draft Persistence

If a user starts creating a task but leaves the screen, the entered text is **automatically saved**.

When the user returns to the task creation screen, the draft content is restored.

This prevents accidental loss of input.

---

## Loading State Simulation

Saving a task simulates a **2-second API delay**.

During this time:

* A loading indicator is displayed
* The save button is disabled

This mimics real-world API behavior.

---

## Local Data Persistence

All tasks are stored locally using **Hive database**, ensuring:

* Fast read/write operations
* Offline capability
* Data persistence across application restarts

---

# Stretch Goal Implemented

**Debounced Search**

Search input waits **300ms** before filtering tasks to prevent excessive UI rebuilds while the user types.

---

# Project Structure

```
lib
│
├── models
│   └── task.dart
│
├── screens
│   ├── task_list_screen.dart
│   └── task_form_screen.dart
│
├── services
│   └── task_service.dart
│
├── widgets
│
└── main.dart
```

---

# Setup Instructions

### 1️⃣ Clone the repository

```
git clone https://github.com/mohul3404/flodo-task-manager.git
```

### 2️⃣ Navigate into the project

```
cd flodo-task-manager
```

### 3️⃣ Install dependencies

```
flutter pub get
```

### 4️⃣ Run the app

```
flutter run
```

---

# Demo Video

A short demo video demonstrating the application can be added here.

Example:

```
Demo Video: https://drive.google.com/file/d/1brg18hhRFE8ZHDCIqkamzGr0qONzIy2r/view?usp=sharing
```

---

# AI Usage Disclosure

AI tools such as **ChatGPT** were used to assist with:

* Flutter UI boilerplate generation
* Debugging Hive filtering issues
* Implementing debounced search logic
* Improving code readability and structure

All architectural decisions, debugging, testing, and integration were performed manually.

Example issue encountered:

When deleting tasks while filtered, the wrong task could be removed because the filtered index did not match the Hive box index.
This was resolved by identifying the real task index inside the Hive box before deletion.

---

# Author

**Mohul Bansal**

GitHub:
https://github.com/mohul3404

---

# Assignment

Flodo AI – Flutter Take-Home Assignment
Track B – Mobile Specialist
