# PrepWise — Smart Study Planner
### "Study smarter. Perform better."

A production-quality iOS app built with SwiftUI + MVVM that generates personalized study schedules, tracks performance, and adapts when you fall behind.

---

## 📁 Project Structure

```
PrepWise/
├── PrepWiseApp.swift          # @main entry point + RootView
├── AppState.swift             # Global onboarding state
│
├── Models/
│   └── StudyTask.swift        # StudyTask, Difficulty, TaskStatus, ScheduledDay,
│                              # SubjectAnalytics, PomodoroSession
│
├── ViewModels/
│   ├── TaskViewModel.swift    # Central VM: tasks, schedule, analytics
│   └── FocusViewModel.swift   # Pomodoro timer state machine
│
├── Views/
│   ├── OnboardingView.swift   # Animated full-screen onboarding
│   ├── MainTabView.swift      # TabView container (injects VMs)
│   ├── DashboardView.swift    # Home: greeting, today's plan, stats, deadlines
│   ├── AddTaskView.swift      # Form: new task + real-time algorithm preview
│   ├── PlanView.swift         # Smart plan grouped by day
│   ├── AnalyticsView.swift    # Charts: ring, subject bars, weekly trend, insights
│   ├── FocusView.swift        # Pomodoro timer with ring animation
│   └── SettingsView.swift     # Preferences and data reset
│
├── Components/
│   └── TaskRowView.swift      # Animated checkbox task row (reused everywhere)
│
├── Services/
│   ├── SchedulingService.swift   # 🧠 Core scheduling algorithm
│   ├── AnalyticsService.swift    # Per-subject analytics & weak-area detection
│   ├── StorageService.swift      # JSON persistence via UserDefaults
│   └── NotificationService.swift # UNUserNotification scheduling
│
└── Utils/
    ├── DesignSystem.swift     # Colors, spacing, radii, button styles, shared components
    └── SampleData.swift       # Realistic demo data for first launch
```

---

## 🚀 Running in Xcode

### Requirements
- Xcode 15.0+
- iOS 17.0+ deployment target (iOS 16+ for Charts framework)
- Swift 5.9+

### Steps

1. **Create a new Xcode project**
   - File → New → Project → iOS App
   - Product Name: `PrepWise`
   - Interface: SwiftUI
   - Language: Swift
   - Uncheck "Include Tests" (optional)

2. **Copy all files** into the project, maintaining the folder structure above.
   - Drag folders into Xcode's Project Navigator
   - Make sure "Copy items if needed" and "Create groups" are selected

3. **Set minimum deployment target**
   - Select the project root → Targets → PrepWise → Deployment Info
   - Set iOS to **16.0** or higher (for Swift Charts)

4. **Add capabilities** (optional, for notifications):
   - Signing & Capabilities → + Capability → Push Notifications
   - Also add Background Modes if needed

5. **Build & Run** (`⌘R`) on Simulator or device.

> **First launch:** Sample data loads automatically from `SampleData.swift` so the UI is fully populated immediately.

---

## 🧠 Scheduling Algorithm — Deep Dive

### Overview

The algorithm in `SchedulingService.swift` transforms a flat list of tasks into a day-by-day study schedule that:
- Respects your deadline for each task
- Prioritises urgent/difficult subjects
- Caps daily workload at a configurable limit
- Adapts when tasks are missed

---

### Step 1: Priority Score Calculation

For every task:

```swift
priority = (1.0 / max(daysLeft, 1)) * 10.0 + difficulty.weight * 2.0
```

| Component | Effect |
|-----------|--------|
| `1 / daysLeft × 10` | Urgency multiplier — tasks due tomorrow score ~10, tasks due in 10 days score ~1 |
| `difficulty.weight × 2` | Easy=1.0, Medium=1.5, Hard=2.0 — adds up to 4 points for Hard tasks |

**Example:**
- Mathematics exam in 2 days, Hard: `(1/2)*10 + 2.0*2 = 5 + 4 = 9.0`
- Physics exam in 10 days, Medium: `(1/10)*10 + 1.5*2 = 1 + 3 = 4.0`

Mathematics gets scheduled first.

---

### Step 2: Sort by Priority

Tasks are sorted highest-score-first before distribution, ensuring the most critical subjects always get the earliest available slots.

---

### Step 3: Day Distribution

For each task (in priority order):
1. Find all available study days (Mon–Fri by default) between today and the deadline
2. Walk each day and fill available capacity: `remaining = dailyLimit - hoursAlreadyAssigned`
3. Allocate `min(remainingTaskHours, dayCapacity)` to that day
4. Continue across days until all task hours are scheduled

This ensures **balanced workloads** — no day exceeds the daily cap, even when many tasks overlap.

---

### Step 4: Adaptive Rescheduling

When a task is marked as missed (`rescheduleTask(id:)` is called):

```swift
task.priorityScore += 1.5       // Urgency boost
task.deadline += 1 day          // Extend (buffer for rescheduling)
schedule = generateSchedule(for: allTasks)  // Full re-run
```

This ensures missed work **cascades forward** intelligently and automatically reprioritises against everything else.

---

### Readiness Score

```swift
readiness = completedRatio - (overdueCount × 0.05)
```

Displayed as "Exam Readiness: X%" on the dashboard. It penalises overdue tasks and rewards consistent completion.

---

## 🎨 Design System

All design tokens live in `DesignSystem.swift`:

| Token | Value |
|-------|-------|
| Primary | `#4F6EF7` (Indigo) |
| Success | `#22C55E` (Green) |
| Warning | `#F97316` (Orange) |
| Danger  | `#EF4444` (Red) |
| Background | `#F2F3F8` |
| Card radius | 20pt |
| Card shadow | 6–12pt blur, 6% black |

Reusable components: `AnimatedProgressBar`, `CircularProgressRing`, `TagView`, `PrimaryButtonStyle`, `CardModifier`.

---

## ✨ Features

| Feature | Implementation |
|---------|---------------|
| Personalized schedule | `SchedulingService.generateSchedule()` |
| Adaptive rescheduling | `SchedulingService.reschedule()` + priority boost |
| Exam readiness score | `SchedulingService.readinessScore()` |
| Subject analytics | `AnalyticsService.subjectAnalytics()` |
| Weekly trend | `AnalyticsService.weeklyHours()` |
| Pomodoro timer | `FocusViewModel` state machine |
| Phase transitions (focus/break) | Automatic after timer completes |
| Local notifications | `NotificationService` + `UNUserNotificationCenter` |
| Dark mode | Supported natively via SwiftUI color semantics |
| Persistence | JSON via `UserDefaults` (swap for Core Data trivially) |
| Sample data | `SampleData.swift` on first launch |

---

## 🔄 Swapping to Core Data

`StorageService` is the only persistence layer. Replace `saveTasks()` / `loadTasks()` with Core Data fetch/save calls and nothing else changes — the ViewModels and Views are storage-agnostic.

---

## 📝 License

MIT — build freely.
