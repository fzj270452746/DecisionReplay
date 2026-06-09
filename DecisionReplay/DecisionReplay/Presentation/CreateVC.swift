import UIKit

final class CreateVC: UIViewController {

    private let scrollView  = UIScrollView()
    private let stack       = UIStackView(axis: .vertical, spacing: 24)
    private let titleField  = StyledField(placeholder: "e.g. Should I quit my job?")
    private var categoryPicker: CategoryPicker!
    private var moodPicker:     MoodPicker!
    private let stressSlider   = LabeledSlider(label: "Pressure", min: 0, max: 100, step: 1)
    private let gainSlider     = LabeledSlider(label: "Expected Gain", min: 1, max: 10, step: 1)
    private let riskSlider     = LabeledSlider(label: "Risk Level", min: 1, max: 10, step: 1)
    private var branchBox: BranchInputBox!
    private let thoughtsView   = StyledTextView(placeholder: "What's on your mind?")
    private var reviewPicker:  ReviewDatePicker!
    private let saveBtn        = GoldButton(title: "Save Decision")
    private var keyboardOffset: CGFloat = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        categoryPicker = CategoryPicker()
        categoryPicker.onManage = { [weak self] in
            self?.present(CategoryManagerVC(), animated: true)
        }
        moodPicker     = MoodPicker()
        branchBox      = BranchInputBox()
        reviewPicker   = ReviewDatePicker()
        buildLayout()
        saveBtn.addTarget(self, action: #selector(save), for: .touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(kbShow(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(kbHide),
            name: UIResponder.keyboardWillHideNotification, object: nil)
        let dismissKb = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        dismissKb.cancelsTouchesInView = false
        view.addGestureRecognizer(dismissKb)
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func buildLayout() {
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeBtn.tintColor = Theme.ivoryDim
        closeBtn.addTarget(self, action: #selector(dismiss_), for: .touchUpInside)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false

        let header = UILabel()
        header.text = "New Decision"
        header.font = Theme.title(22)
        header.textColor = Theme.ivory

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        saveBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubviews(scrollView, closeBtn, saveBtn)
        scrollView.addSubview(stack)

        [header,
         section("Title"), titleField,
         section("Category"), categoryPicker,
         section("Mood"), moodPicker,
         stressSlider, gainSlider, riskSlider,
         section("Options (Branches)"), branchBox,
         section("Your Thoughts"), thoughtsView,
         section("Review In"), reviewPicker
        ].forEach { stack.addArrangedSubview($0) }

        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: safe.topAnchor, constant: 8),
            closeBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            closeBtn.widthAnchor.constraint(equalToConstant: 44),
            closeBtn.heightAnchor.constraint(equalToConstant: 44),

            scrollView.topAnchor.constraint(equalTo: safe.topAnchor, constant: 56),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: saveBtn.topAnchor, constant: -8),

            stack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: Theme.pad),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -Theme.pad),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -Theme.pad * 2),

            saveBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Theme.pad),
            saveBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Theme.pad),
            saveBtn.bottomAnchor.constraint(equalTo: safe.bottomAnchor, constant: -16),
            saveBtn.heightAnchor.constraint(equalToConstant: Theme.scale(52))
        ])
    }

    private func section(_ t: String) -> UILabel {
        let l = UILabel()
        l.text = t.uppercased()
        l.font = Theme.label(11)
        l.textColor = Theme.gold
        return l
    }

    @objc private func save() {
        guard let title = titleField.text, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            shake(titleField); return
        }
        let branches = branchBox.branches()
        guard !branches.isEmpty else { shake(branchBox); return }

        let d = Decision(
            title: title,
            category: categoryPicker.selected,
            mood: moodPicker.selected,
            stress: Int(stressSlider.value),
            branches: branches,
            chosenBranchID: branchBox.chosenID(),
            expectedGain: Int(gainSlider.value),
            riskLevel: Int(riskSlider.value),
            thoughts: thoughtsView.text ?? "",
            reviewAt: reviewPicker.date
        )
        DecisionArchive.shared.save(d)
        dismiss_()
    }

    @objc private func dismiss_() { dismiss(animated: true) }

    private func shake(_ v: UIView) {
        let anim = CAKeyframeAnimation(keyPath: "position.x")
        anim.values = [0, -8, 8, -6, 6, -4, 4, 0]
        anim.keyTimes = [0, 0.1, 0.2, 0.35, 0.5, 0.65, 0.8, 1]
        anim.duration = 0.4
        anim.isAdditive = true
        v.layer.add(anim, forKey: nil)
    }

    @objc private func kbShow(_ n: Notification) {
        guard let frame = n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scrollView.contentInset.bottom = frame.height
    }

    @objc private func kbHide() {
        scrollView.contentInset.bottom = 0
    }
}
