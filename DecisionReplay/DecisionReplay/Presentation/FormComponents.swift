import UIKit

// MARK: - StyledField

final class StyledField: UITextField {
    init(placeholder: String) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        font = Theme.body(16)
        textColor = Theme.ivory
        backgroundColor = Theme.navyCard
        layer.cornerRadius = 12
        clipsToBounds = true
        attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: Theme.ivoryDim])
        let pad = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        leftView = pad; leftViewMode = .always
        rightView = pad.clone(); rightViewMode = .always
        heightAnchor.constraint(equalToConstant: Theme.scale(48)).isActive = true
    }
    required init?(coder: NSCoder) { fatalError() }
}

// MARK: - StyledTextView

final class StyledTextView: UITextView {
    private let hint: String
    private let hintLbl = UILabel()

    init(placeholder: String) {
        self.hint = placeholder
        super.init(frame: .zero, textContainer: nil)
        font = Theme.body(15)
        textColor = Theme.ivory
        backgroundColor = Theme.navyCard
        layer.cornerRadius = 12
        clipsToBounds = true
        textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        heightAnchor.constraint(equalToConstant: Theme.scale(120)).isActive = true

        hintLbl.text = placeholder
        hintLbl.font = Theme.body(15)
        hintLbl.textColor = Theme.ivoryDim
        hintLbl.numberOfLines = 0
        hintLbl.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hintLbl)
        NSLayoutConstraint.activate([
            hintLbl.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            hintLbl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14)
        ])
        NotificationCenter.default.addObserver(
            self, selector: #selector(textChanged), name: UITextView.textDidChangeNotification, object: self)
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func textChanged() { hintLbl.isHidden = !text.isEmpty }
}

// MARK: - CategoryPicker

final class CategoryPicker: UIView {
    var selected: Category = .work

    // Called by owning VC when it wants to open the manager sheet
    var onManage: (() -> Void)?

    private let cv: UICollectionView = {
        let flow = UICollectionViewFlowLayout()
        flow.scrollDirection = .horizontal
        flow.minimumInteritemSpacing = 8
        flow.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        let v = UICollectionView(frame: .zero, collectionViewLayout: flow)
        v.backgroundColor = .clear
        v.showsHorizontalScrollIndicator = false
        v.register(ChipCell.self, forCellWithReuseIdentifier: ChipCell.id)
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let manageBtn: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "slider.horizontal.3"), for: .normal)
        b.tintColor = Theme.gold
        b.translatesAutoresizingMaskIntoConstraints = false
        b.widthAnchor.constraint(equalToConstant: 36).isActive = true
        return b
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        cv.dataSource = self
        cv.delegate = self

        manageBtn.addTarget(self, action: #selector(tappedManage), for: .touchUpInside)

        let row = UIStackView(axis: .horizontal, spacing: 4, alignment: .center)
        row.translatesAutoresizingMaskIntoConstraints = false
        [cv, manageBtn].forEach { row.addArrangedSubview($0) }
        addSubview(row)
        row.pin(to: self)
        heightAnchor.constraint(equalToConstant: 44).isActive = true

        NotificationCenter.default.addObserver(
            self, selector: #selector(categoriesChanged), name: .categoriesUpdated, object: nil)
    }
    required init?(coder: NSCoder) { fatalError() }
    deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func tappedManage() { onManage?() }

    @objc private func categoriesChanged() {
        // Re-anchor selection to .work if custom category was deleted
        if !CategoryStore.shared.all.contains(selected) { selected = .work }
        cv.reloadData()
    }
}

extension CategoryPicker: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ cv: UICollectionView, numberOfItemsInSection _: Int) -> Int {
        CategoryStore.shared.all.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        let cell = cv.dequeueReusableCell(withReuseIdentifier: ChipCell.id, for: ip) as! ChipCell
        let cat = CategoryStore.shared.all[ip.item]
        cell.configure(cat.symbol + " " + cat.label, selected: cat == selected)
        return cell
    }

    func collectionView(_ cv: UICollectionView, didSelectItemAt ip: IndexPath) {
        selected = CategoryStore.shared.all[ip.item]
        self.cv.reloadData()
    }
}

// MARK: - MoodPicker

final class MoodPicker: UIView {
    var selected: Mood = .neutral

    override init(frame: CGRect) {
        super.init(frame: frame)
        let stack = UIStackView(axis: .horizontal, spacing: 12, distribution: .fillEqually)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        stack.pin(to: self)
        heightAnchor.constraint(equalToConstant: 52).isActive = true

        Mood.allCases.sorted(by: { $0.rawValue > $1.rawValue }).forEach { mood in
            let btn = UIButton(type: .system)
            btn.setTitle(mood.emoji, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 28)
            btn.tag = mood.rawValue
            btn.backgroundColor = Theme.navyCard
            btn.layer.cornerRadius = 10
            btn.clipsToBounds = true
            btn.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
        }
        updateSelection()
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func tap(_ sender: UIButton) {
        selected = Mood(rawValue: sender.tag) ?? .neutral
        updateSelection()
    }

    private func updateSelection() {
        guard let stack = subviews.first as? UIStackView else { return }
        stack.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { btn in
            let active = btn.tag == selected.rawValue
            btn.backgroundColor = active ? Theme.gold.withAlphaComponent(0.3) : Theme.navyCard
            btn.layer.borderWidth = active ? 1.5 : 0
            btn.layer.borderColor = active ? Theme.gold.cgColor : nil
        }
    }
}

// MARK: - LabeledSlider

final class LabeledSlider: UIView {
    var value: Float { slider.value }

    private let slider = UISlider()
    private let valLbl = UILabel()
    private let lbl    = UILabel()

    init(label: String, min: Float, max: Float, step: Float) {
        super.init(frame: .zero)
        lbl.text = label
        lbl.font = Theme.label(12)
        lbl.textColor = Theme.gold

        slider.minimumValue = min; slider.maximumValue = max
        slider.value = (min + max) / 2
        slider.minimumTrackTintColor = Theme.gold
        slider.maximumTrackTintColor = Theme.navyRaised
        slider.addTarget(self, action: #selector(changed), for: .valueChanged)

        valLbl.font = Theme.mono(14)
        valLbl.textColor = Theme.ivory

        let row = UIStackView(axis: .horizontal, spacing: 8, alignment: .center)
        [lbl, UIView(), valLbl].forEach { row.addArrangedSubview($0) }
        let v = UIStackView(axis: .vertical, spacing: 6)
        [row, slider].forEach { v.addArrangedSubview($0) }
        v.translatesAutoresizingMaskIntoConstraints = false
        addSubview(v); v.pin(to: self)
        updateLabel()
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func changed() { updateLabel() }
    private func updateLabel() { valLbl.text = "\(Int(slider.value))" }
}

// MARK: - BranchInputBox

final class BranchInputBox: UIView {

    private let stack = UIStackView(axis: .vertical, spacing: 8)
    private var rows: [BranchRow] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        let addBtn = UIButton(type: .system)
        addBtn.setTitle("+ Add option", for: .normal)
        addBtn.tintColor = Theme.gold
        addBtn.titleLabel?.font = Theme.body(14)
        addBtn.contentHorizontalAlignment = .left
        addBtn.addTarget(self, action: #selector(addRow), for: .touchUpInside)
        addBtn.translatesAutoresizingMaskIntoConstraints = false

        let v = UIStackView(axis: .vertical, spacing: 10)
        v.translatesAutoresizingMaskIntoConstraints = false
        [stack, addBtn].forEach { v.addArrangedSubview($0) }
        addSubview(v); v.pin(to: self)
        addRow(); addRow()
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func addRow() {
        guard rows.count < 5 else { return }
        let idx = rows.count
        let letters = ["A","B","C","D","E"]
        let row = BranchRow(label: "Option \(letters[idx])")
        row.onRemove = { [weak self, weak row] in
            guard let self, let row else { return }
            self.stack.removeArrangedSubview(row); row.removeFromSuperview()
            self.rows.removeAll { $0 === row }
        }
        rows.append(row); stack.addArrangedSubview(row)
    }

    func branches() -> [Branch] {
        rows.compactMap { row in
            let t = row.text.trimmingCharacters(in: .whitespaces)
            return t.isEmpty ? nil : Branch(text: t)
        }
    }

    func chosenID() -> UUID? { nil }
}

private final class BranchRow: UIView {
    var text: String { field.text ?? "" }
    var onRemove: (() -> Void)?

    private let field = UITextField()

    init(label: String) {
        super.init(frame: .zero)
        field.placeholder = label
        field.font = Theme.body(14)
        field.textColor = Theme.ivory
        field.attributedPlaceholder = NSAttributedString(string: label, attributes: [.foregroundColor: Theme.ivoryDim])

        let bg = UIView()
        bg.backgroundColor = Theme.navyCard
        bg.layer.cornerRadius = 10
        bg.clipsToBounds = true
        bg.translatesAutoresizingMaskIntoConstraints = false

        let rm = UIButton(type: .system)
        rm.setImage(UIImage(systemName: "minus.circle"), for: .normal)
        rm.tintColor = Theme.ivoryDim
        rm.addTarget(self, action: #selector(remove), for: .touchUpInside)

        let row = UIStackView(axis: .horizontal, spacing: 8, alignment: .center)
        row.translatesAutoresizingMaskIntoConstraints = false
        [field, rm].forEach { row.addArrangedSubview($0) }
        let pad = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        field.leftView = pad; field.leftViewMode = .always

        addSubview(bg); addSubview(row)
        bg.pin(to: self)
        row.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            row.leadingAnchor.constraint(equalTo: leadingAnchor),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            heightAnchor.constraint(equalToConstant: Theme.scale(44))
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
    @objc private func remove() { onRemove?() }
}

// MARK: - ReviewDatePicker

final class ReviewDatePicker: UIView {
    var date: Date = Date.days(30)

    private let presets: [(String, Int)] = [
        ("7d", 7), ("30d", 30), ("90d", 90), ("180d", 180), ("1yr", 365)
    ]
    private var selectedPreset = 1
    private let customPicker: UIDatePicker = {
        let p = UIDatePicker()
        p.datePickerMode = .date
        p.minimumDate = Date.days(1)
        if #available(iOS 14, *) { p.preferredDatePickerStyle = .compact }
        p.tintColor = Theme.gold
        p.isHidden = true
        return p
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        let row = UIStackView(axis: .horizontal, spacing: 6, distribution: .fillEqually)
        presets.enumerated().forEach { i, preset in
            let btn = UIButton(type: .system)
            btn.setTitle(preset.0, for: .normal)
            btn.titleLabel?.font = Theme.body(13)
            btn.tag = i
            btn.layer.cornerRadius = 10
            btn.clipsToBounds = true
            btn.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
            row.addArrangedSubview(btn)
        }
        let customBtn = UIButton(type: .system)
        customBtn.setTitle("Custom", for: .normal)
        customBtn.titleLabel?.font = Theme.body(13)
        customBtn.tintColor = Theme.ivory
        customBtn.tag = -1
        customBtn.layer.cornerRadius = 10
        customBtn.clipsToBounds = true
        customBtn.addTarget(self, action: #selector(tap(_:)), for: .touchUpInside)
        row.addArrangedSubview(customBtn)

        customPicker.addTarget(self, action: #selector(customChanged), for: .valueChanged)

        let v = UIStackView(axis: .vertical, spacing: 10)
        v.translatesAutoresizingMaskIntoConstraints = false
        [row, customPicker].forEach { v.addArrangedSubview($0) }
        addSubview(v); v.pin(to: self)
        row.heightAnchor.constraint(equalToConstant: 40).isActive = true
        updateButtons(in: row)
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func tap(_ btn: UIButton) {
        if btn.tag == -1 {
            customPicker.isHidden.toggle()
        } else {
            selectedPreset = btn.tag
            date = Date.days(presets[btn.tag].1)
            customPicker.isHidden = true
            if let row = subviews.first?.subviews.first as? UIStackView { updateButtons(in: row) }
        }
    }

    @objc private func customChanged() { date = customPicker.date }

    private func updateButtons(in row: UIStackView) {
        row.arrangedSubviews.compactMap { $0 as? UIButton }.forEach { btn in
            let sel = btn.tag == selectedPreset
            btn.backgroundColor = sel ? Theme.gold.withAlphaComponent(0.25) : Theme.navyCard
            btn.tintColor = sel ? Theme.gold : Theme.ivoryDim
        }
    }
}

// MARK: - GoldButton

final class GoldButton: UIButton {
    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        titleLabel?.font = Theme.title(16)
        setTitleColor(Theme.navy, for: .normal)
        backgroundColor = Theme.gold
        layer.cornerRadius = 14
        clipsToBounds = true
    }
    required init?(coder: NSCoder) { fatalError() }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.75 : 1 }
    }
}

// MARK: - ChipCell

final class ChipCell: UICollectionViewCell {
    static let id = "ChipCell"
    private let lbl = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        lbl.font = Theme.body(12)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(lbl)
        contentView.layer.cornerRadius = 8
        contentView.clipsToBounds = true
        NSLayoutConstraint.activate([
            lbl.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            lbl.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            lbl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            lbl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(_ text: String, selected: Bool) {
        lbl.text = text
        lbl.textColor = selected ? Theme.navy : Theme.ivory
        contentView.backgroundColor = selected ? Theme.gold : Theme.navyCard
    }
}

// UIView helper to clone padding view
private extension UIView {
    func clone() -> UIView { UIView(frame: frame) }
}
