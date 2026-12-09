
import UIKit

class ViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var taskCountLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - Properties

    private var tasks: [TaskModel] = []

    private var displayedTasks: [TaskModel] = []

    private let emptyStateView = UIView()

    private let emptyStateImageView = UIImageView()

    private let emptyStateTitleLabel = UILabel()

    private let emptyStateMessageLabel = UILabel()

    // MARK: - View Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTableView()
        setupSearchBar()
        setupFilter()
        setupEmptyState()
        loadTasks()
    }

    // MARK: - Table View Setup

    private func setupTableView() {

        tableView.delegate = self
        tableView.dataSource = self

        tableView.register(
            UITableViewCell.self,
            forCellReuseIdentifier: "TaskCell"
        )

        tableView.keyboardDismissMode = .onDrag

        tableView.tableFooterView = UIView()
    }

    // MARK: - Search Bar Setup

    private func setupSearchBar() {

        searchBar.delegate = self

        searchBar.placeholder = "Search tasks"
    }

    // MARK: - Filter Setup

    private func setupFilter() {

        filterSegmentedControl.selectedSegmentIndex = 0

        filterSegmentedControl.addTarget(
            self,
            action: #selector(filterChanged),
            for: .valueChanged
        )
    }

    // MARK: - Filter Changed

    @objc private func filterChanged() {

        applyFilters()
    }

    // MARK: - Empty State Setup

    private func setupEmptyState() {

        emptyStateView.backgroundColor = .clear

        // Image View

        emptyStateImageView.contentMode = .scaleAspectFit

        emptyStateImageView.tintColor = .secondaryLabel

        emptyStateImageView.translatesAutoresizingMaskIntoConstraints = false

        // Title Label

        emptyStateTitleLabel.font = .preferredFont(
            forTextStyle: .title2
        )

        emptyStateTitleLabel.adjustsFontForContentSizeCategory = true

        emptyStateTitleLabel.textColor = .label

        emptyStateTitleLabel.textAlignment = .center

        emptyStateTitleLabel.numberOfLines = 0

        // Message Label

        emptyStateMessageLabel.font = .preferredFont(
            forTextStyle: .subheadline
        )

        emptyStateMessageLabel.adjustsFontForContentSizeCategory = true

        emptyStateMessageLabel.textColor = .secondaryLabel

        emptyStateMessageLabel.textAlignment = .center

        emptyStateMessageLabel.numberOfLines = 0

        // Stack View

        let stackView = UIStackView(
            arrangedSubviews: [
                emptyStateImageView,
                emptyStateTitleLabel,
                emptyStateMessageLabel
            ]
        )

        stackView.axis = .vertical

        stackView.alignment = .center

        stackView.spacing = 12

        stackView.translatesAutoresizingMaskIntoConstraints = false

        emptyStateView.addSubview(stackView)

        // Constraints

        NSLayoutConstraint.activate([

            emptyStateImageView.widthAnchor.constraint(
                equalToConstant: 64
            ),

            emptyStateImageView.heightAnchor.constraint(
                equalToConstant: 64
            ),

            stackView.centerXAnchor.constraint(
                equalTo: emptyStateView.centerXAnchor
            ),

            stackView.centerYAnchor.constraint(
                equalTo: emptyStateView.centerYAnchor
            ),

            stackView.leadingAnchor.constraint(
                equalTo: emptyStateView.leadingAnchor,
                constant: 24
            ),

            stackView.trailingAnchor.constraint(
                equalTo: emptyStateView.trailingAnchor,
                constant: -24
            )
        ])
    }

    // MARK: - Update Empty State

    private func updateEmptyState() {

        guard displayedTasks.isEmpty else {

            tableView.backgroundView = nil

            tableView.separatorStyle = .singleLine

            return
        }

        let searchText = (searchBar.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let title: String

        let message: String

        let imageName: String

        if tasks.isEmpty {

            title = "No Tasks Yet"

            message = "Tap the + button to add your first task."

            imageName = "checklist"

        } else if !searchText.isEmpty {

            title = "No Results Found"

            message = "Try a different search term."

            imageName = "magnifyingglass"

        } else {

            switch filterSegmentedControl.selectedSegmentIndex {

            case 1:

                title = "No Pending Tasks"

                message = "You have completed all your tasks."

                imageName = "checkmark.circle"

            case 2:

                title = "No Completed Tasks"

                message = "Your completed tasks will appear here."

                imageName = "checkmark.circle"

            default:

                title = "No Tasks"

                message = "Tap the + button to add a task."

                imageName = "checklist"
            }
        }

        emptyStateTitleLabel.text = title

        emptyStateMessageLabel.text = message

        emptyStateImageView.image = UIImage(
            systemName: imageName
        )

        tableView.backgroundView = emptyStateView

        tableView.separatorStyle = .none
    }

    // MARK: - Load Tasks

    private func loadTasks() {

        tasks = TaskStorage.shared.fetchTasks()

        applyFilters()
    }

    // MARK: - Apply Search and Filters

    private func applyFilters() {

        var filteredTasks = tasks

        // Filter by completion status

        switch filterSegmentedControl.selectedSegmentIndex {

        case 1:

            filteredTasks = filteredTasks.filter {
                !$0.isCompleted
            }

        case 2:

            filteredTasks = filteredTasks.filter {
                $0.isCompleted
            }

        default:

            break
        }

        // Filter by search text

        let searchText = (searchBar.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if !searchText.isEmpty {

            filteredTasks = filteredTasks.filter { task in

                task.title.localizedCaseInsensitiveContains(
                    searchText
                )
            }
        }

        displayedTasks = filteredTasks

        updateTaskCount()

        updateEmptyState()

        tableView.reloadData()
    }

    // MARK: - Update Task Count

    private func updateTaskCount() {

        let count = displayedTasks.count

        taskCountLabel.text = count == 1
            ? "1 Task"
            : "\(count) Tasks"
    }

    // MARK: - Add Task Button

    @IBAction func addTaskButtonTapped(_ sender: UIBarButtonItem) {

        searchBar.resignFirstResponder()

        let alert = UIAlertController(
            title: "Add Task",
            message: "Enter your task name.",
            preferredStyle: .alert
        )

        alert.addTextField { textField in

            textField.placeholder = "Task name"
            textField.autocapitalizationType = .sentences
        }

        let cancelAction = UIAlertAction(
            title: "Cancel",
            style: .cancel
        )

        let saveAction = UIAlertAction(
            title: "Save",
            style: .default
        ) { [weak self, weak alert] _ in

            guard let self = self else {
                return
            }

            guard let title = alert?.textFields?.first?.text?
                .trimmingCharacters(in: .whitespacesAndNewlines),
                  !title.isEmpty else {

                self.showEmptyTaskAlert()
                return
            }

            self.addTask(title: title)
        }

        alert.addAction(cancelAction)
        alert.addAction(saveAction)

        present(alert, animated: true)
    }

    // MARK: - Add Task

    private func addTask(title: String) {

        let newTask = TaskModel(title: title)

        tasks.insert(newTask, at: 0)

        TaskStorage.shared.saveTasks(tasks)

        applyFilters()
    }

    // MARK: - Edit Task Alert

    private func showEditTaskAlert(task: TaskModel) {

        let alert = UIAlertController(
            title: "Edit Task",
            message: "Update your task name.",
            preferredStyle: .alert
        )

        alert.addTextField { textField in

            textField.text = task.title
            textField.placeholder = "Task name"
            textField.autocapitalizationType = .sentences
        }

        let cancelAction = UIAlertAction(
            title: "Cancel",
            style: .cancel
        )

        let saveAction = UIAlertAction(
            title: "Save",
            style: .default
        ) { [weak self, weak alert] _ in

            guard let self = self else {
                return
            }

            guard let newTitle = alert?.textFields?.first?.text?
                .trimmingCharacters(in: .whitespacesAndNewlines),
                  !newTitle.isEmpty else {

                self.showEmptyTaskAlert()
                return
            }

            self.updateTask(
                id: task.id,
                newTitle: newTitle
            )
        }

        alert.addAction(cancelAction)
        alert.addAction(saveAction)

        present(alert, animated: true)
    }

    // MARK: - Update Task

    private func updateTask(
        id: UUID,
        newTitle: String
    ) {

        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks[index].title = newTitle

        TaskStorage.shared.saveTasks(tasks)

        applyFilters()
    }

    // MARK: - Delete Task

    private func deleteTask(id: UUID) {

        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks.remove(at: index)

        TaskStorage.shared.saveTasks(tasks)

        applyFilters()
    }

    // MARK: - Toggle Task Status

    private func toggleTaskStatus(id: UUID) {

        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks[index].isCompleted.toggle()

        TaskStorage.shared.saveTasks(tasks)

        applyFilters()
    }

    // MARK: - Empty Task Alert

    private func showEmptyTaskAlert() {

        let alert = UIAlertController(
            title: "Invalid Task",
            message: "Please enter a task name.",
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(
                title: "OK",
                style: .default
            )
        )

        present(alert, animated: true)
    }
}

// MARK: - Table View DataSource

extension ViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return displayedTasks.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: "TaskCell",
            for: indexPath
        )

        let task = displayedTasks[indexPath.row]

        var content = cell.defaultContentConfiguration()

        if task.isCompleted {

            content.attributedText = NSAttributedString(
                string: task.title,
                attributes: [
                    .strikethroughStyle:
                        NSUnderlineStyle.single.rawValue,
                    .foregroundColor:
                        UIColor.secondaryLabel
                ]
            )

            content.secondaryText = "Completed"

            content.secondaryTextProperties.color =
                .systemGreen

            content.image = UIImage(
                systemName: "checkmark.circle.fill"
            )

            content.imageProperties.tintColor =
                .systemGreen

        } else {

            content.text = task.title

            content.secondaryText = "Pending"

            content.secondaryTextProperties.color =
                .secondaryLabel

            content.image = UIImage(
                systemName: "circle"
            )

            content.imageProperties.tintColor =
                .systemGray
        }

        cell.contentConfiguration = content

        cell.accessoryType = .disclosureIndicator

        return cell
    }
}

// MARK: - Table View Delegate

extension ViewController: UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(
            at: indexPath,
            animated: true
        )

        searchBar.resignFirstResponder()

        let selectedTask = displayedTasks[indexPath.row]

        showEditTaskAlert(task: selectedTask)
    }

    // MARK: - Swipe to Delete

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let task = displayedTasks[indexPath.row]

        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completionHandler in

            guard let self = self else {
                completionHandler(false)
                return
            }

            self.deleteTask(id: task.id)

            completionHandler(true)
        }

        deleteAction.image = UIImage(
            systemName: "trash"
        )

        let configuration = UISwipeActionsConfiguration(
            actions: [deleteAction]
        )

        configuration.performsFirstActionWithFullSwipe = false

        return configuration
    }

    // MARK: - Swipe to Complete or Pending

    func tableView(
        _ tableView: UITableView,
        leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let task = displayedTasks[indexPath.row]

        let actionTitle = task.isCompleted
            ? "Pending"
            : "Complete"

        let statusAction = UIContextualAction(
            style: .normal,
            title: actionTitle
        ) { [weak self] _, _, completionHandler in

            guard let self = self else {
                completionHandler(false)
                return
            }

            self.toggleTaskStatus(id: task.id)

            completionHandler(true)
        }

        statusAction.backgroundColor = task.isCompleted
            ? .systemOrange
            : .systemGreen

        statusAction.image = UIImage(
            systemName: task.isCompleted
                ? "arrow.uturn.backward"
                : "checkmark"
        )

        let configuration = UISwipeActionsConfiguration(
            actions: [statusAction]
        )

        configuration.performsFirstActionWithFullSwipe = false

        return configuration
    }
}

// MARK: - Search Bar Delegate

extension ViewController: UISearchBarDelegate {

    func searchBar(
        _ searchBar: UISearchBar,
        textDidChange searchText: String
    ) {

        applyFilters()
    }

    func searchBarSearchButtonClicked(
        _ searchBar: UISearchBar
    ) {

        searchBar.resignFirstResponder()
    }
}
