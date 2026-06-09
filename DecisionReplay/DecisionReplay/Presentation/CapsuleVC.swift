import UIKit

final class CapsuleVC: UIViewController {

    private let decision: Decision
    private let scroll = UIScrollView()
    private let stack  = UIStackView(axis: .vertical, spacing: 20)

    init(decision: Decision) {
        self.decision = decision
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        buildHeader()
        buildBody()
        buildReviewSection()
    }

    private func buildHeader() {
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        closeBtn.tintColor = Theme.gold
        closeBtn.setTitle("  Back", for: .normal)
        closeBtn.titleLabel?.font = Theme.body(15)
        closeBtn.tintColor = Theme.gold
        closeBtn.setTitleColor(Theme.gold, for: .normal)
        closeBtn.addTarget(self, action: #selector(close), for: .touchUpInside)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false

        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubviews(closeBtn, scroll)
        scroll.addSubview(stack)

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            closeBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            closeBtn.heightAnchor.constraint(equalToConstant: 44),

            scroll.topAnchor.constraint(equalTo: closeBtn.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: Theme.pad),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -Theme.pad),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -40),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -Theme.pad * 2)
        ])
    }

    private func buildBody() {
        // Category + title
        let catLbl = tag(decision.category.symbol + " " + decision.category.label.uppercased())
        let titleLbl = UILabel()
        titleLbl.text = decision.title
        titleLbl.font = Theme.title(24)
        titleLbl.textColor = Theme.ivory
        titleLbl.numberOfLines = 0

        // Meta row
        let created = metaItem("Created", value: decision.createdAt.shortString)
        let reviewDate = metaItem("Review", value: decision.reviewAt.shortString)
        let metaRow = UIStackView(axis: .horizontal, spacing: 16)
        [created, reviewDate, UIView()].forEach { metaRow.addArrangedSubview($0) }

        // Mood + Stress
        let moodStr = decision.mood.emoji + " " + decision.mood.label
        let moodLbl = metaItem("Mood", value: moodStr)
        let stressLbl = metaItem("Pressure", value: "\(decision.stress)/100")
        let gainLbl  = metaItem("Expected Gain", value: "\(decision.expectedGain)/10")
        let riskLbl  = metaItem("Risk Level", value: "\(decision.riskLevel)/10")
        let statsRow = UIStackView(axis: .horizontal, spacing: 16, distribution: .fillEqually)
        [moodLbl, stressLbl, gainLbl, riskLbl].forEach { statsRow.addArrangedSubview($0) }

        // Branches
        let branchCard = BranchesCard(decision: decision)

        // Thoughts
        let thoughtsCard = InfoCard(label: "Thoughts", text: decision.thoughts)

        // Capsule countdown (if sealed)
        let countdownCard: UIView
        if decision.reflection == nil && !decision.isReviewDue {
            let days = decision.daysUntilReview
            countdownCard = CapsuleSealView(days: days)
        } else {
            countdownCard = UIView()
        }

        [catLbl, titleLbl, metaRow, statsRow, branchCard, thoughtsCard, countdownCard]
            .forEach { stack.addArrangedSubview($0) }
    }

    private func buildReviewSection() {
        if let r = decision.reflection {
            stack.addArrangedSubview(sectionTitle("Your Reflection"))
            stack.addArrangedSubview(ReflectionCard(reflection: r))
        } else if decision.isReviewDue {
            let btn = GoldButton(title: "Write My Reflection")
            btn.addTarget(self, action: #selector(openReview), for: .touchUpInside)
            btn.heightAnchor.constraint(equalToConstant: Theme.scale(52)).isActive = true
            stack.addArrangedSubview(btn)
        }
    }

    private func tag(_ t: String) -> UILabel {
        let l = UILabel(); l.text = t; l.font = Theme.label(11); l.textColor = Theme.gold; return l
    }

    private func sectionTitle(_ t: String) -> UILabel {
        let l = UILabel(); l.text = t.uppercased(); l.font = Theme.label(11); l.textColor = Theme.gold; return l
    }

    private func metaItem(_ label: String, value: String) -> UIView {
        let l = UILabel(); l.text = label; l.font = Theme.label(10); l.textColor = Theme.ivoryDim
        let v = UILabel(); v.text = value; v.font = Theme.body(13);  v.textColor = Theme.ivory; v.numberOfLines = 2
        let s = UIStackView(axis: .vertical, spacing: 2); [l, v].forEach { s.addArrangedSubview($0) }; return s
    }

    @objc private func close() { dismiss(animated: true) }

    @objc private func openReview() {
        let vc = ReviewVC(decision: decision)
        let nav = UINavigationController(rootViewController: vc)
        nav.setNavigationBarHidden(true, animated: false)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true) { [weak self] in self?.close() }
    }
}

// MARK: - Sub-views

private final class BranchesCard: UIView {
    init(decision: Decision) {
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let v = UIStackView(axis: .vertical, spacing: 8)
        v.translatesAutoresizingMaskIntoConstraints = false
        let hdr = UILabel(); hdr.text = "OPTIONS"; hdr.font = Theme.label(10); hdr.textColor = Theme.gold
        v.addArrangedSubview(hdr)
        decision.branches.forEach { branch in
            let chosen = branch.id == decision.chosenBranchID
            let row = UIStackView(axis: .horizontal, spacing: 8, alignment: .center)
            let dot = UIView()
            dot.backgroundColor = chosen ? Theme.gold : Theme.navyRaised
            dot.layer.cornerRadius = 5; dot.clipsToBounds = true
            dot.widthAnchor.constraint(equalToConstant: 10).isActive = true
            dot.heightAnchor.constraint(equalToConstant: 10).isActive = true
            let lbl = UILabel(); lbl.text = branch.text
            lbl.font = chosen ? Theme.body(14).withWeight(.semibold) : Theme.body(14)
            lbl.textColor = chosen ? Theme.ivory : Theme.ivoryDim
            if chosen {
                let tag = UILabel(); tag.text = "CHOSEN"; tag.font = Theme.label(9)
                tag.textColor = Theme.gold
                [dot, lbl, UIView(), tag].forEach { row.addArrangedSubview($0) }
            } else {
                [dot, lbl].forEach { row.addArrangedSubview($0) }
            }
            v.addArrangedSubview(row)
        }
        addSubview(v)
        v.pin(to: self, insets: UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14))
    }
    required init?(coder: NSCoder) { fatalError() }
}

private final class InfoCard: UIView {
    init(label: String, text: String) {
        super.init(frame: .zero)
        guard !text.isEmpty else { return }
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let hdr = UILabel(); hdr.text = label.uppercased(); hdr.font = Theme.label(10); hdr.textColor = Theme.gold
        let body = UILabel(); body.text = text; body.font = Theme.body(14); body.textColor = Theme.ivory
        body.numberOfLines = 0
        let v = UIStackView(axis: .vertical, spacing: 6); [hdr, body].forEach { v.addArrangedSubview($0) }
        v.translatesAutoresizingMaskIntoConstraints = false; addSubview(v)
        v.pin(to: self, insets: UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14))
    }
    required init?(coder: NSCoder) { fatalError() }
}

private final class CapsuleSealView: UIView {
    init(days: Int) {
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let lock = UIImageView(image: UIImage(systemName: "lock.fill"))
        lock.tintColor = Theme.gold; lock.contentMode = .scaleAspectFit
        lock.translatesAutoresizingMaskIntoConstraints = false
        let msg = UILabel()
        msg.text = days == 0 ? "Opening soon..." : "Opens in \(days) day\(days == 1 ? "" : "s")"
        msg.font = Theme.body(16); msg.textColor = Theme.ivoryDim; msg.textAlignment = .center
        let sub = UILabel()
        sub.text = "This decision is sealed in the time capsule."
        sub.font = Theme.label(11); sub.textColor = Theme.goldDim; sub.textAlignment = .center
        let v = UIStackView(axis: .vertical, spacing: 10, alignment: .center)
        v.translatesAutoresizingMaskIntoConstraints = false
        [lock, msg, sub].forEach { v.addArrangedSubview($0) }
        addSubview(v)
        NSLayoutConstraint.activate([
            lock.widthAnchor.constraint(equalToConstant: 32), lock.heightAnchor.constraint(equalToConstant: 32),
            v.centerXAnchor.constraint(equalTo: centerXAnchor),
            v.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            v.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -20),
            v.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 20),
            v.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -20)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}

private final class ReflectionCard: UIView {
    init(reflection: Reflection) {
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius; clipsToBounds = true
        let v = UIStackView(axis: .vertical, spacing: 10)
        v.translatesAutoresizingMaskIntoConstraints = false

        func row(_ l: String, _ val: String) -> UIView {
            let lbl = UILabel(); lbl.text = l; lbl.font = Theme.label(10); lbl.textColor = Theme.gold
            let v2 = UILabel(); v2.text = val; v2.font = Theme.body(14); v2.textColor = Theme.ivory; v2.numberOfLines = 0
            let s = UIStackView(axis: .vertical, spacing: 2); [lbl, v2].forEach { s.addArrangedSubview($0) }; return s
        }

        v.addArrangedSubview(row("ACTUAL OUTCOME", reflection.actualOutcome))
        let metrics = UIStackView(axis: .horizontal, spacing: 16, distribution: .fillEqually)
        [row("SATISFACTION", "\(reflection.satisfaction)/10"),
         row("REGRET", "\(reflection.regret)/10"),
         row("WOULD REPEAT", reflection.wouldChooseAgain ? "Yes" : "No")]
            .forEach { metrics.addArrangedSubview($0) }
        v.addArrangedSubview(metrics)
        if !reflection.messageToSelf.isEmpty {
            v.addArrangedSubview(row("MESSAGE TO PAST SELF", reflection.messageToSelf))
        }
        addSubview(v)
        v.pin(to: self, insets: UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14))
    }
    required init?(coder: NSCoder) { fatalError() }
}

private extension UIFont {
    func withWeight(_ w: UIFont.Weight) -> UIFont {
        UIFont.systemFont(ofSize: pointSize, weight: w)
    }
}
