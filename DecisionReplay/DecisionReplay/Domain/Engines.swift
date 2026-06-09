import Foundation

// MARK: - TimelineComposer

struct TimelineComposer {
    struct Section {
        let year: Int
        var items: [Decision]
    }

    static func compose(_ decisions: [Decision]) -> [Section] {
        let sorted = decisions.sorted { $0.createdAt > $1.createdAt }
        var map: [Int: [Decision]] = [:]
        for d in sorted {
            let y = Calendar.current.component(.year, from: d.createdAt)
            map[y, default: []].append(d)
        }
        return map.keys.sorted(by: >).map { Section(year: $0, items: map[$0]!) }
    }
}

// MARK: - ReportEngine

struct ReportEngine {

    struct AnnualReport {
        let year: Int
        let total: Int
        let reviewed: Int
        let successRate: Double
        let regretRate: Double
        let topCategory: Category?
        let regretCategory: Category?
        let pivotDecision: Decision?
        let bestDecision: Decision?
        let worstDecision: Decision?
    }

    static func build(year: Int, from decisions: [Decision]) -> AnnualReport {
        let cal = Calendar.current
        let all = decisions.filter { cal.component(.year, from: $0.createdAt) == year }
        let done = all.filter { $0.reflection != nil }

        let sRate = done.isEmpty ? 0 : Double(done.filter { $0.reflection!.satisfaction >= 7 }.count) / Double(done.count)
        let rRate = done.isEmpty ? 0 : Double(done.filter { $0.reflection!.regret >= 7 }.count) / Double(done.count)

        var catSuccess: [Category: (successes: Int, total: Int)] = [:]
        for d in done {
            let success = d.reflection!.satisfaction >= 7
            var pair = catSuccess[d.category] ?? (successes: 0, total: 0)
            pair.total += 1
            if success { pair.successes += 1 }
            catSuccess[d.category] = pair
        }
        let topCat    = catSuccess.max { ratio($0.value) < ratio($1.value) }?.key
        let regretCat = catSuccess.min { ratio($0.value) < ratio($1.value) }?.key
        let pivot = all.max { $0.stress < $1.stress }
        let best  = done.max { $0.reflection!.satisfaction < $1.reflection!.satisfaction }
        let worst = done.max { $0.reflection!.regret < $1.reflection!.regret }

        return AnnualReport(
            year: year, total: all.count, reviewed: done.count,
            successRate: sRate, regretRate: rRate,
            topCategory: topCat, regretCategory: regretCat,
            pivotDecision: pivot, bestDecision: best, worstDecision: worst
        )
    }

    private static func ratio(_ v: (successes: Int, total: Int)) -> Double {
        v.total == 0 ? 0 : Double(v.successes) / Double(v.total)
    }

    static func availableYears(_ decisions: [Decision]) -> [Int] {
        Set(decisions.map { Calendar.current.component(.year, from: $0.createdAt) })
            .sorted(by: >)
    }

    // MARK: Portrait Stats

    struct CategoryStat {
        let category: Category
        let total: Int
        let successRate: Double
        let regretRate: Double
    }

    static func categoryStats(_ decisions: [Decision]) -> [CategoryStat] {
        var map: [Category: [Decision]] = [:]
        for d in decisions {
            var arr = map[d.category] ?? []
            arr.append(d)
            map[d.category] = arr
        }
        return map.map { cat, items in
            let r = items.filter { $0.reflection != nil }
            let sr = r.isEmpty ? 0 : Double(r.filter { $0.reflection!.satisfaction >= 7 }.count) / Double(r.count)
            let rr = r.isEmpty ? 0 : Double(r.filter { $0.reflection!.regret >= 7 }.count) / Double(r.count)
            return CategoryStat(category: cat, total: items.count, successRate: sr, regretRate: rr)
        }.sorted { $0.total > $1.total }
    }

    struct MoodStat {
        let mood: Mood
        let regretRate: Double
        let count: Int
    }

    static func moodStats(_ decisions: [Decision]) -> [MoodStat] {
        var map: [Mood: [Decision]] = [:]
        for d in decisions {
            var arr = map[d.mood] ?? []
            arr.append(d)
            map[d.mood] = arr
        }
        return map.map { mood, items in
            let r = items.filter { $0.reflection != nil }
            let rr = r.isEmpty ? 0 : Double(r.filter { $0.reflection!.regret >= 7 }.count) / Double(r.count)
            return MoodStat(mood: mood, regretRate: rr, count: items.count)
        }.sorted { $0.count > $1.count }
    }

    // [day: count] for heatmap
    static func heatmap(_ decisions: [Decision]) -> [Date: Int] {
        var map: [Date: Int] = [:]
        let cal = Calendar.current
        for d in decisions {
            let day = cal.startOfDay(for: d.createdAt)
            map[day, default: 0] += 1
        }
        return map
    }
}
