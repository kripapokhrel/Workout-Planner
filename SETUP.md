# WorkoutCalendar iOS App — Setup Guide

## 1. Create the Xcode project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Set:
   - **Product Name:** `WorkoutCalendar`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - Uncheck "Include Tests" (optional)
4. Save it anywhere you like

---

## 2. Add the source files

Delete the placeholder `ContentView.swift` Xcode created, then drag in
all the `.swift` files from this folder, keeping the group structure:

```
WorkoutCalendar/
├── App/
│   └── WorkoutCalendarApp.swift
├── Models/
│   └── Models.swift
├── Services/
│   ├── WorkoutParser.swift
│   └── CalendarService.swift
├── ViewModels/
│   └── WorkoutViewModel.swift
└── Views/
    ├── ContentView.swift
    ├── WorkoutInputView.swift
    ├── PreviewView.swift
    └── SupportingViews.swift
```

When Xcode asks, make sure **"Copy items if needed"** is checked and the
target `WorkoutCalendar` is ticked.

---

## 3. Add the Calendar permission key

1. In the Project Navigator, click on **WorkoutCalendar** (the project, not a folder)
2. Select the **WorkoutCalendar** target → **Info** tab
3. Under **Custom iOS Target Properties**, click **+** and add:

| Key | Type | Value |
|-----|------|-------|
| `NSCalendarsFullAccessUsageDescription` | String | `WorkoutCalendar needs calendar access to create your weekly workout events.` |

Without this key the app will crash when it requests permission.

---

## 4. Enable the EventKit capability (iOS 17+)

1. Go to the target → **Signing & Capabilities** tab
2. Click **+ Capability**
3. Search for and add **Calendars** (or it may already be included automatically once you add the Info.plist key)

---

## 5. Create the "Fitness" calendar

Before running the app, make sure a calendar named **Fitness** exists in
the Apple Calendar app on your iPhone (or simulator):

- Open Calendar → tap **Calendars** at the bottom → tap **Add Calendar**
- Name it exactly `Fitness`

The calendar name is set in `CalendarService.swift`:
```swift
init(calendarName: String = "Fitness")
```
Change the default there if you want a different name.

---

## 6. Run

- Select a simulator or your physical iPhone
- Hit **⌘R**
- On first launch, the app will ask for Calendar permission — tap **Allow**

---

## How to use

1. **Paste** your Apple Note text into the text editor
2. **Set Day 1** = the weekday your split starts on (e.g. Monday)
3. **Set start date** = when you want the first event to land
4. **Set times** = 2:00 PM – 3:00 PM (or whatever you prefer)
5. Tap **Preview Events** — review the parsed days and exercise lists
6. Tap **Add to Fitness Calendar** — done!

The app skips duplicates automatically, so it's safe to run more than once.

---

## Note format the parser expects

```
WORKOUT SPLIT
Day 1: Lower Body A
Day 2: Upper Body
Day 3: Lower Body B
Day 4: Rest

WORKOUT TIME
2:00 PM

EXERCISES
Day 1 — Lower Body A (Glute Focus):
- Hip Thrusts | 3x15
- Romanian Deadlift | 3x12
- Leg Press | 4x10

Day 2 — Upper Body:
- Bench Press | 4x8
- Cable Row | 3x12
```

- `WORKOUT SPLIT`, `WORKOUT TIME`, `EXERCISES` must be on their own lines (all caps)
- Day headers can be `Day N — Split Name (optional note):` or classic ALL CAPS like `PUSH DAY`
- Exercise lines can start with `- ` or not
- `|` separates exercise name from sets/reps
