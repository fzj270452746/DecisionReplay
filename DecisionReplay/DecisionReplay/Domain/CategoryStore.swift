import Foundation

// Persists user-created categories; built-ins are always prepended at runtime.
final class CategoryStore {
    static let shared = CategoryStore()
    private init() { load() }

    private(set) var customs: [Category] = []

    var all: [Category] { Category.builtIns + customs }

    func find(id: String) -> Category {
        all.first { $0.id == id } ?? .other
    }

    func add(label: String, symbol: String) {
        let c = Category(id: UUID().uuidString, label: label, symbol: symbol, isBuiltIn: false)
        customs.append(c)
        save()
        notify()
    }

    func update(_ category: Category, label: String, symbol: String) {
        guard let i = customs.firstIndex(where: { $0.id == category.id }) else { return }
        customs[i].label = label
        customs[i].symbol = symbol
        save()
        notify()
    }

    func delete(_ category: Category) {
        customs.removeAll { $0.id == category.id }
        save()
        notify()
    }

    // MARK: Persistence

    private var url: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("custom_categories.json")
    }

    private func save() {
        try? JSONEncoder().encode(customs).write(to: url)
    }

    private func load() {
        guard let data = try? Data(contentsOf: url) else { return }
        customs = (try? JSONDecoder().decode([Category].self, from: data)) ?? []
    }

    private func notify() {
        NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
    }
}

extension Notification.Name {
    static let categoriesUpdated = Notification.Name("categoriesUpdated")
}
