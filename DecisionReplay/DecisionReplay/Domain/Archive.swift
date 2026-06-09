import Foundation

final class DecisionArchive {
    static let shared = DecisionArchive()

    private(set) var decisions: [Decision] = []

    private let storeURL: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("decisions.json")
    }()

    private init() { load() }

    func save(_ d: Decision) {
        if let i = decisions.firstIndex(where: { $0.id == d.id }) {
            decisions[i] = d
        } else {
            decisions.append(d)
            ReplayEngine.shared.schedule(d)
        }
        persist()
        broadcast()
    }

    func addReflection(_ r: Reflection, to id: UUID) {
        guard let i = decisions.firstIndex(where: { $0.id == id }) else { return }
        decisions[i].reflection = r
        ReplayEngine.shared.cancel(id)
        persist()
        broadcast()
    }

    func delete(_ id: UUID) {
        decisions.removeAll { $0.id == id }
        ReplayEngine.shared.cancel(id)
        persist()
        broadcast()
    }

    private func load() {
        guard let data = try? Data(contentsOf: storeURL) else { return }
        decisions = (try? JSONDecoder().decode([Decision].self, from: data)) ?? []
    }

    private func persist() {
        let data = try? JSONEncoder().encode(decisions)
        try? data?.write(to: storeURL, options: .atomic)
    }

    private func broadcast() {
        NotificationCenter.default.post(name: .archiveUpdated, object: nil)
    }
}

extension Notification.Name {
    static let archiveUpdated = Notification.Name("dr.archiveUpdated")
}
