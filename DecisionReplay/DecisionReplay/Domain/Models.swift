import Foundation

// MARK: - Category

struct Category: Codable, Hashable, Identifiable {
    let id: String          // stable key, used in Decision storage
    var label: String
    var symbol: String      // emoji
    var isBuiltIn: Bool

    static func == (lhs: Category, rhs: Category) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Category {
    static let work         = Category(id: "work",         label: "Work",         symbol: "💼", isBuiltIn: true)
    static let startup      = Category(id: "startup",      label: "Startup",      symbol: "🚀", isBuiltIn: true)
    static let relationship = Category(id: "relationship", label: "Relationship", symbol: "❤️", isBuiltIn: true)
    static let study        = Category(id: "study",        label: "Study",        symbol: "📚", isBuiltIn: true)
    static let investment   = Category(id: "investment",   label: "Investment",   symbol: "📈", isBuiltIn: true)
    static let health       = Category(id: "health",       label: "Health",       symbol: "🏃", isBuiltIn: true)
    static let family       = Category(id: "family",       label: "Family",       symbol: "🏠", isBuiltIn: true)
    static let travel       = Category(id: "travel",       label: "Travel",       symbol: "✈️", isBuiltIn: true)
    static let other        = Category(id: "other",        label: "Other",        symbol: "⚡️", isBuiltIn: true)

    static let builtIns: [Category] = [.work, .startup, .relationship, .study, .investment, .health, .family, .travel, .other]
}

// MARK: - Mood

enum Mood: Int, Codable, CaseIterable {
    case elated = 4, content = 3, neutral = 2, worried = 1, distressed = 0

    var emoji: String {
        switch self {
        case .elated:     return "😀"
        case .content:    return "🙂"
        case .neutral:    return "😐"
        case .worried:    return "😟"
        case .distressed: return "😭"
        }
    }

    var label: String {
        switch self {
        case .elated:     return "Elated"
        case .content:    return "Content"
        case .neutral:    return "Neutral"
        case .worried:    return "Worried"
        case .distressed: return "Distressed"
        }
    }
}

// MARK: - Branch

struct Branch: Codable, Identifiable {
    var id: UUID
    var text: String

    init(text: String) {
        self.id = UUID()
        self.text = text
    }
}

// MARK: - Reflection

struct Reflection: Codable {
    var actualOutcome: String
    var satisfaction: Int     // 0-10
    var regret: Int           // 0-10
    var wouldChooseAgain: Bool
    var messageToSelf: String
    var reviewedAt: Date
}

// MARK: - Decision

struct Decision: Codable, Identifiable {
    var id: UUID
    var title: String
    var category: Category
    var mood: Mood
    var stress: Int
    var branches: [Branch]
    var chosenBranchID: UUID?
    var expectedGain: Int
    var riskLevel: Int
    var thoughts: String
    var createdAt: Date
    var reviewAt: Date
    var reflection: Reflection?

    var isReviewDue: Bool {
        reflection == nil && Date() >= reviewAt
    }

    var daysUntilReview: Int {
        max(0, Calendar.current.dateComponents([.day], from: Date(), to: reviewAt).day ?? 0)
    }

    var chosenBranch: Branch? {
        branches.first { $0.id == chosenBranchID }
    }

    init(title: String, category: Category, mood: Mood, stress: Int,
         branches: [Branch], chosenBranchID: UUID?,
         expectedGain: Int, riskLevel: Int, thoughts: String, reviewAt: Date) {
        self.id = UUID()
        self.title = title
        self.category = category
        self.mood = mood
        self.stress = stress
        self.branches = branches
        self.chosenBranchID = chosenBranchID
        self.expectedGain = expectedGain
        self.riskLevel = riskLevel
        self.thoughts = thoughts
        self.createdAt = Date()
        self.reviewAt = reviewAt
    }
}
