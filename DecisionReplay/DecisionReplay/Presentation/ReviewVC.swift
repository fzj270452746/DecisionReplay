import UIKit

final class ReviewVC: UIViewController {

    private let decision: Decision
    private let scroll = UIScrollView()
    private let stack  = UIStackView(axis: .vertical, spacing: 20)

    private let outcomeField  = StyledTextView(placeholder: "What actually happened?")
    private let satisfSlider  = LabeledSlider(label: "Satisfaction", min: 0, max: 10, step: 1)
    private let regretSlider  = LabeledSlider(label: "Regret", min: 0, max: 10, step: 1)
    private let repeatPicker  = RepeatPicker()
    private let messageField  = StyledTextView(placeholder: "Dear past me…")
    private let saveBtn       = GoldButton(title: "Complete Reflection")

    init(decision: Decision) {
        self.decision = decision
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        buildLayout()
        saveBtn.addTarget(self, action: #selector(save), for: .touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(kbShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(kbHide),
            name: UIResponder.keyboardWillHideNotification, object: nil)
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func buildLayout() {
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeBtn.tintColor = Theme.ivoryDim
        closeBtn.addTarget(self, action: #selector(close), for: .touchUpInside)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false

        let titleLbl = UILabel()
        titleLbl.text = "Reflect on: \(decision.title)"
        titleLbl.font = Theme.title(18)
        titleLbl.textColor = Theme.ivory
        titleLbl.numberOfLines = 2
        titleLbl.translatesAutoresizingMaskIntoConstraints = false

        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        saveBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubviews(closeBtn, titleLbl, scroll, saveBtn)
        scroll.addSubview(stack)

        [section("What Actually Happened"), outcomeField,
         satisfSlider, regretSlider,
         section("Would you choose the same?"), repeatPicker,
         section("Message to Past Self"), messageField
        ].forEach { stack.addArrangedSubview($0) }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            closeBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            closeBtn.widthAnchor.constraint(equalToConstant: 44),
            closeBtn.heightAnchor.constraint(equalToConstant: 44),

            titleLbl.topAnchor.constraint(equalTo: safe.topAnchor, constant: 16),
            titleLbl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.pad),
            titleLbl.trailingAnchor.constraint(equalTo: closeBtn.leadingAnchor, constant: -8),

            scroll.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 12),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: saveBtn.topAnchor, constant: -8),

            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: Theme.pad),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -Theme.pad),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -Theme.pad * 2),

            saveBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.pad),
            saveBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.pad),
            saveBtn.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
            saveBtn.heightAnchor.constraint(equalToConstant: Theme.scale(52))
        ])
    }

    private func section(_ t: String) -> UILabel {
        let l = UILabel(); l.text = t.uppercased(); l.font = Theme.label(11); l.textColor = Theme.gold; return l
    }

    @objc private func save() {
        let outcome = outcomeField.text ?? ""
        guard !outcome.trimmingCharacters(in: .whitespaces).isEmpty else {
            let a = CAKeyframeAnimation(keyPath: "position.x")
            a.values = [0, -8, 8, -6, 6, 0]; a.keyTimes = [0, 0.1, 0.3, 0.5, 0.7, 1]
            a.duration = 0.4; a.isAdditive = true; outcomeField.layer.add(a, forKey: nil)
            return
        }
        let r = Reflection(
            actualOutcome: outcome,
            satisfaction: Int(satisfSlider.value),
            regret: Int(regretSlider.value),
            wouldChooseAgain: repeatPicker.answer,
            messageToSelf: messageField.text ?? "",
            reviewedAt: Date()
        )
        DecisionArchive.shared.addReflection(r, to: decision.id)
        dismiss(animated: true)
    }

    @objc private func close() { dismiss(animated: true) }

    @objc private func kbShow(_ n: Notification) {
        guard let f = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scroll.contentInset.bottom = f.height
    }
    @objc private func kbHide() { scroll.contentInset.bottom = 0 }
}

// MARK: - RepeatPicker

final class RepeatPicker: UIView {
    var answer = true

    override init(frame: CGRect) {
        super.init(frame: frame)
        let yes = choiceBtn("Yes, again", tag: 1)
        let no  = choiceBtn("No, differently", tag: 0)
        let row = UIStackView(axis: .horizontal, spacing: 12, distribution: .fillEqually)
        [yes, no].forEach { row.addArrangedSubview($0) }
        row.translatesAutoresizingMaskIntoConstraints = false; addSubview(row); row.pin(to: self)
        row.heightAnchor.constraint(equalToConstant: 48).isActive = true
        update(in: row)
    }
    required init?(coder: NSCoder) { fatalError() }

    private func choiceBtn(_ title: String, tag: Int) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal); b.titleLabel?.font = Theme.body(14)
        b.layer.cornerRadius = 10; b.clipsToBounds = true; b.tag = tag
        b.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
        return b
    }

    @objc private func tap(_ btn: UIButton) {
        answer = btn.tag == 1
        if let row = subviews.first as? UIStackView { update(in: row) }
    }

    private func update(in row: UIStackView) {
        row.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { b in
            let sel = (b.tag == 1) == answer
            b.backgroundColor = sel ? Theme.gold.withAlphaComponent(0.25) : Theme.navyCard
            b.setTitleColor(sel ? Theme.gold : Theme.ivoryDim, for: .normal)
            b.layer.borderWidth = sel ? 1.5 : 0
            b.layer.borderColor = sel ? Theme.gold.cgColor : nil
        }
    }
}
