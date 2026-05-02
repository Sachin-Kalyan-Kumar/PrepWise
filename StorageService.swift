// Services/StorageService.swift
// Lightweight JSON persistence using UserDefaults.
// For production, swap the backend with Core Data by keeping this interface identical.

import Foundation

final class StorageService {
    static let shared = StorageService()
    private let tasksKey = "prepwise_tasks"

    private init() {}

    // MARK: - Save

    func saveTasks(_ tasks: [StudyTask]) {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: tasksKey)
        }
    }

    // MARK: - Load

    func loadTasks() -> [StudyTask] {
        guard
            let data = UserDefaults.standard.data(forKey: tasksKey),
            let tasks = try? JSONDecoder().decode([StudyTask].self, from: data)
        else {
            return SampleData.tasks  // preload demo data on first launch
        }
        return tasks
    }

    // MARK: - Reset

    func clearAll() {
        UserDefaults.standard.removeObject(forKey: tasksKey)
    }
}
