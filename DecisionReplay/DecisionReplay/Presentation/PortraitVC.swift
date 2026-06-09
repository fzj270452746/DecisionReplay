import UIKit

final class PortraitVC: UIViewController {

    private let scroll = UIScrollView()
    private let stack  = UIStackView(axis: .vertical, spacing: 24)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(stack)
        scroll.pin(to: view)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: Theme.pad),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -Theme.pad),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -40),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -Theme.pad * 2)
        ])

        NotificationCenter.default.addObserver(
            self, selector: #selector(reload), name: .archiveUpdated, object: nil)
        reload()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let ds = DecisionArchive.shared.decisions
        if ds.isEmpty { buildEmpty(); return }
        buildHeatmap(ds)
        buildCategoryChart(ds)
        buildMoodChart(ds)
    }

    private func buildEmpty() {
        let lbl = UILabel()
        lbl.text = "No decisions to analyze yet."
        lbl.font = Theme.body(15); lbl.textColor = Theme.ivoryDim; lbl.textAlignment = .center
        stack.addArrangedSubview(lbl)
    }

    private func buildHeatmap(_ ds: [Decision]) {
        stack.addArrangedSubview(sectionHeader("Decision Heatmap"))
        let heatmap = HeatmapView()
        heatmap.configure(with: ReportEngine.heatmap(ds))
        heatmap.heightAnchor.constraint(equalToConstant: HeatmapView.preferredHeight).isActive = true
        stack.addArrangedSubview(heatmap)
    }

    private func buildCategoryChart(_ ds: [Decision]) {
        stack.addArrangedSubview(sectionHeader("By Category"))
        let stats = ReportEngine.categoryStats(ds)
        let card = CategoryChartView(stats: stats)
        stack.addArrangedSubview(card)
    }

    private func buildMoodChart(_ ds: [Decision]) {
        stack.addArrangedSubview(sectionHeader("Mood & Regret"))
        let stats = ReportEngine.moodStats(ds)
        let card = MoodChartView(stats: stats)
        stack.addArrangedSubview(card)
    }

    private func sectionHeader(_ t: String) -> UILabel {
        let l = UILabel(); l.text = t.uppercased()
        l.font = Theme.label(11); l.textColor = Theme.gold; return l
    }
}

// MARK: - CategoryChartView

final class CategoryChartView: UIView {
    init(stats: [ReportEngine.CategoryStat]) {
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let v = UIStackView(axis: .vertical, spacing: 14)
        v.translatesAutoresizingMaskIntoConstraints = false
        stats.prefix(6).forEach { s in
            let bar = BarRow(stat: s)
            v.addArrangedSubview(bar)
        }
        addSubview(v)
        v.pin(to: self, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
    }
    required init?(coder: NSCoder) { fatalError() }
}

private final class BarRow: UIView {
    init(stat: ReportEngine.CategoryStat) {
        super.init(frame: .zero)
        let catLbl = UILabel()
        catLbl.text = stat.category.symbol + " " + stat.category.label
        catLbl.font = Theme.body(13); catLbl.textColor = Theme.ivory
        catLbl.setContentHuggingPriority(.required, for: .horizontal)
        catLbl.translatesAutoresizingMaskIntoConstraints = false

        let totalLbl = UILabel()
        totalLbl.text = "\(stat.total)"
        totalLbl.font = Theme.mono(12); totalLbl.textColor = Theme.ivoryDim
        totalLbl.textAlignment = .right
        totalLbl.translatesAutoresizingMaskIntoConstraints = false

        let track = UIView(); track.backgroundColor = Theme.navyRaised; track.layer.cornerRadius = 3; track.clipsToBounds = true
        track.translatesAutoresizingMaskIntoConstraints = false
        let fill = UIView(); fill.backgroundColor = Theme.gold; fill.layer.cornerRadius = 3; fill.clipsToBounds = true
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        let header = UIStackView(axis: .horizontal, spacing: 8, alignment: .center)
        header.translatesAutoresizingMaskIntoConstraints = false
        [catLbl, UIView(), totalLbl].forEach { header.addArrangedSubview($0) }

        addSubviews(header, track)
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: topAnchor),
            header.leadingAnchor.constraint(equalTo: leadingAnchor),
            header.trailingAnchor.constraint(equalTo: trailingAnchor),

            track.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 6),
            track.leadingAnchor.constraint(equalTo: leadingAnchor),
            track.trailingAnchor.constraint(equalTo: trailingAnchor),
            track.bottomAnchor.constraint(equalTo: bottomAnchor),
            track.heightAnchor.constraint(equalToConstant: 6),

            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: CGFloat(stat.successRate))
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - MoodChartView

final class MoodChartView: UIView {
    init(stats: [ReportEngine.MoodStat]) {
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let v = UIStackView(axis: .vertical, spacing: 12)
        v.translatesAutoresizingMaskIntoConstraints = false
        stats.forEach { s in
            let row = UIStackView(axis: .horizontal, spacing: 12, alignment: .center)
            let emoji = UILabel(); emoji.text = s.mood.emoji; emoji.font = .systemFont(ofSize: 22)
            emoji.setContentHuggingPriority(.required, for: .horizontal)

            let lbl = UILabel(); lbl.text = s.mood.label; lbl.font = Theme.body(13); lbl.textColor = Theme.ivory
            lbl.setContentHuggingPriority(.required, for: .horizontal)

            let rate = UILabel()
            rate.text = s.count == 0 ? "—" : "\(Int(s.regretRate * 100))% regret"
            rate.font = Theme.mono(12); rate.textColor = s.regretRate > 0.5 ? Theme.danger : Theme.ivoryDim
            rate.textAlignment = .right

            [emoji, lbl, UIView(), rate].forEach { row.addArrangedSubview($0) }
            v.addArrangedSubview(row)
        }
        addSubview(v)
        v.pin(to: self, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
    }
    required init?(coder: NSCoder) { fatalError() }
}
