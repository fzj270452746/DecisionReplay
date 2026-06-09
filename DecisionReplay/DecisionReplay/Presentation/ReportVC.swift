import UIKit

final class ReportVC: UIViewController {

    private let scroll  = UIScrollView()
    private let stack   = UIStackView(axis: .vertical, spacing: 20)
    private let yearBar = YearSelector()
    private var currentYear = Calendar.current.component(.year, from: Date())

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        yearBar.translatesAutoresizingMaskIntoConstraints = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubviews(yearBar, scroll)
        scroll.addSubview(stack)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            yearBar.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            yearBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            yearBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            yearBar.heightAnchor.constraint(equalToConstant: 44),

            scroll.topAnchor.constraint(equalTo: yearBar.bottomAnchor, constant: 8),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: Theme.pad),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -Theme.pad),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -40),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -Theme.pad * 2)
        ])

        yearBar.onYearChange = { [weak self] y in
            self?.currentYear = y; self?.reload()
        }
        NotificationCenter.default.addObserver(
            self, selector: #selector(reload), name: .archiveUpdated, object: nil)
        reload()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let ds = DecisionArchive.shared.decisions
        let years = ReportEngine.availableYears(ds)
        yearBar.configure(years: years, selected: currentYear)

        let report = ReportEngine.build(year: currentYear, from: ds)
        if report.total == 0 {
            let l = UILabel(); l.text = "No decisions recorded in \(currentYear)."
            l.font = Theme.body(15); l.textColor = Theme.ivoryDim; l.textAlignment = .center
            stack.addArrangedSubview(l)
            return
        }
        buildReport(report, decisions: ds)
    }

    private func buildReport(_ r: ReportEngine.AnnualReport, decisions: [Decision]) {
        // Year headline
        let titleLbl = UILabel()
        titleLbl.text = "\(r.year) Decision Report"
        titleLbl.font = Theme.title(26); titleLbl.textColor = Theme.gold; titleLbl.numberOfLines = 1
        stack.addArrangedSubview(titleLbl)

        // Stats grid
        let grid = UIStackView(axis: .horizontal, spacing: 12, distribution: .fillEqually)
        [statTile("Total", "\(r.total)"),
         statTile("Reviewed", "\(r.reviewed)"),
         statTile("Success", "\(Int(r.successRate * 100))%"),
         statTile("Regret", "\(Int(r.regretRate * 100))%")]
            .forEach { grid.addArrangedSubview($0) }
        stack.addArrangedSubview(grid)

        // Category highlights
        if let top = r.topCategory {
            stack.addArrangedSubview(highlightCard(
                icon: "🏆", label: "Best Category", value: top.symbol + " " + top.label))
        }
        if let worst = r.regretCategory {
            stack.addArrangedSubview(highlightCard(
                icon: "⚠️", label: "Most Regretted", value: worst.symbol + " " + worst.label))
        }

        // Key decisions
        if let pivot = r.pivotDecision {
            stack.addArrangedSubview(decisionCard("Biggest Turning Point", pivot))
        }
        if let best = r.bestDecision {
            stack.addArrangedSubview(decisionCard("Best Decision", best))
        }
        if let worst = r.worstDecision {
            stack.addArrangedSubview(decisionCard("Hardest Regret", worst))
        }

        // Export button
        let exportBtn = GoldButton(title: "Export Report")
        exportBtn.addTarget(self, action: #selector(export_), for: .touchUpInside)
        exportBtn.heightAnchor.constraint(equalToConstant: Theme.scale(52)).isActive = true
        stack.addArrangedSubview(exportBtn)
    }

    private func statTile(_ label: String, _ value: String) -> UIView {
        let card = UIView(); card.backgroundColor = Theme.navyCard; card.layer.cornerRadius = 12; card.clipsToBounds = true
        let lbl = UILabel(); lbl.text = label; lbl.font = Theme.label(10); lbl.textColor = Theme.ivoryDim; lbl.textAlignment = .center
        let val = UILabel(); val.text = value; val.font = Theme.mono(22); val.textColor = Theme.gold; val.textAlignment = .center
        let v = UIStackView(axis: .vertical, spacing: 4, alignment: .center)
        [val, lbl].forEach { v.addArrangedSubview($0) }
        v.translatesAutoresizingMaskIntoConstraints = false; card.addSubview(v)
        v.pin(to: card, insets: UIEdgeInsets(top: 14, left: 8, bottom: 14, right: 8))
        return card
    }

    private func highlightCard(icon: String, label: String, value: String) -> UIView {
        let card = UIView(); card.backgroundColor = Theme.navyCard; card.layer.cornerRadius = Theme.radius; card.clipsToBounds = true
        let row = UIStackView(axis: .horizontal, spacing: 12, alignment: .center)
        let ico = UILabel(); ico.text = icon; ico.font = .systemFont(ofSize: 24)
        let sub = UIStackView(axis: .vertical, spacing: 2)
        let lbl = UILabel(); lbl.text = label.uppercased(); lbl.font = Theme.label(10); lbl.textColor = Theme.gold
        let val = UILabel(); val.text = value; val.font = Theme.body(16); val.textColor = Theme.ivory
        [lbl, val].forEach { sub.addArrangedSubview($0) }
        [ico, sub].forEach { row.addArrangedSubview($0) }
        row.translatesAutoresizingMaskIntoConstraints = false; card.addSubview(row)
        row.pin(to: card, insets: UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16))
        return card
    }

    private func decisionCard(_ label: String, _ d: Decision) -> UIView {
        return highlightCard(icon: d.category.symbol, label: label, value: d.title)
    }

    @objc private func export_() {
        let report = ReportEngine.build(year: currentYear, from: DecisionArchive.shared.decisions)
        let md = buildMarkdown(report)
        let items: [Any] = [md]
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        vc.popoverPresentationController?.sourceView = view
        present(vc, animated: true)
    }

    private func buildMarkdown(_ r: ReportEngine.AnnualReport) -> String {
        var lines = ["# \(r.year) Decision Report", "",
                     "**Total decisions:** \(r.total)",
                     "**Reviewed:** \(r.reviewed)",
                     "**Success rate:** \(Int(r.successRate * 100))%",
                     "**Regret rate:** \(Int(r.regretRate * 100))%", ""]
        if let c = r.topCategory    { lines += ["**Best category:** \(c.label)"] }
        if let c = r.regretCategory { lines += ["**Most regretted:** \(c.label)"] }
        lines += ["", "---", "Generated by Decision Replay"]
        return lines.joined(separator: "\n")
    }
}

// MARK: - YearSelector

private final class YearSelector: UIView {
    var onYearChange: ((Int) -> Void)?
    private var years: [Int] = []
    private var selected: Int = Calendar.current.component(.year, from: Date())
    private let scroll = UIScrollView()
    private var btns: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scroll); scroll.pin(to: self)
        scroll.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(years: [Int], selected: Int) {
        self.years = years; self.selected = selected
        scroll.subviews.forEach { $0.removeFromSuperview() }
        btns = []
        var x: CGFloat = 0
        years.forEach { year in
            let b = UIButton(type: .system)
            b.setTitle("\(year)", for: .normal); b.titleLabel?.font = Theme.mono(15)
            b.frame = CGRect(x: x, y: 4, width: 72, height: 36)
            b.layer.cornerRadius = 10; b.clipsToBounds = true; b.tag = year
            b.addTarget(self, action: #selector(pick(_:)), for: .touchUpInside)
            scroll.addSubview(b); btns.append(b); x += 80
        }
        scroll.contentSize = CGSize(width: x, height: 44)
        updateButtons()
    }

    @objc private func pick(_ b: UIButton) {
        selected = b.tag; updateButtons(); onYearChange?(selected)
    }

    private func updateButtons() {
        btns.forEach { b in
            let sel = b.tag == selected
            b.backgroundColor = sel ? Theme.gold.withAlphaComponent(0.25) : .clear
            b.setTitleColor(sel ? Theme.gold : Theme.ivoryDim, for: .normal)
        }
    }
}
