
import Foundation

final class TaskStorage {

    // MARK: - Singleton

    static let shared = TaskStorage()

    private init() {}

    // MARK: - Storage Key

    private let storageKey = "savedTasks"

    // MARK: - Save Tasks

    func saveTasks(_ tasks: [TaskModel]) {

        do {
            let encodedData = try JSONEncoder().encode(tasks)

            UserDefaults.standard.set(
                encodedData,
                forKey: storageKey
            )

        } catch {
            print("Error saving tasks: \(error)")
        }
    }

    // MARK: - Fetch Tasks

    func fetchTasks() -> [TaskModel] {

        guard let savedData = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return []
        }

        do {
            let tasks = try JSONDecoder().decode(
                [TaskModel].self,
                from: savedData
            )

            return tasks

        } catch {
            print("Error fetching tasks: \(error)")
            return []
        }
    }
}
