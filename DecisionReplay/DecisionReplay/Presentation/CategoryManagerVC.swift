import UIKit

final class CategoryManagerVC: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .grouped)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        setupHeader()
        setupTable()
        NotificationCenter.default.addObserver(
            self, selector: #selector(reload), name: .categoriesUpdated, object: nil)
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func setupHeader() {
        let bar = UIView()
        bar.backgroundColor = Theme.navyCard
        bar.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel()
        title.text = "Categories"
        title.font = Theme.title(20)
        title.textColor = Theme.ivory

        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeBtn.tintColor = Theme.ivoryDim
        closeBtn.addTarget(self, action: #selector(close), for: .touchUpInside)

        let addBtn = UIButton(type: .system)
        addBtn.setImage(UIImage(systemName: "plus"), for: .normal)
        addBtn.tintColor = Theme.gold
        addBtn.addTarget(self, action: #selector(addCategory), for: .touchUpInside)

        [title, closeBtn, addBtn].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            bar.addSubview($0)
        }

        view.addSubview(bar)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: safe.topAnchor),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.heightAnchor.constraint(equalToConstant: 56),

            closeBtn.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 16),
            closeBtn.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            closeBtn.widthAnchor.constraint(equalToConstant: 40),
            closeBtn.heightAnchor.constraint(equalToConstant: 40),

            title.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            title.centerYAnchor.constraint(equalTo: bar.centerYAnchor),

            addBtn.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -16),
            addBtn.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            addBtn.widthAnchor.constraint(equalToConstant: 40),
            addBtn.heightAnchor.constraint(equalToConstant: 40)
        ])

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: bar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupTable() {
        tableView.backgroundColor = Theme.navy
        tableView.separatorColor = Theme.navyRaised
        tableView.register(CategoryRow.self, forCellReuseIdentifier: CategoryRow.id)
        tableView.dataSource = self
        tableView.delegate = self
    }

    @objc private func reload() { tableView.reloadData() }

    @objc private func close() { dismiss(animated: true) }

    @objc private func addCategory() {
        present(CategoryEditSheet(category: nil), animated: true)
    }
}

// MARK: - UITableViewDataSource / Delegate

extension CategoryManagerVC: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int { 2 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? Category.builtIns.count : CategoryStore.shared.customs.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Built-in" : "Custom"
    }

    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        (view as? UITableViewHeaderFooterView)?.textLabel?.textColor = Theme.gold
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CategoryRow.id, for: indexPath) as! CategoryRow
        let cat = indexPath.section == 0
            ? Category.builtIns[indexPath.row]
            : CategoryStore.shared.customs[indexPath.row]
        cell.configure(cat)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 56 }

    // Only custom categories can be edited/deleted
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        indexPath.section == 1
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard indexPath.section == 1 else { return nil }
        let cat = CategoryStore.shared.customs[indexPath.row]

        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, done in
            self?.present(CategoryEditSheet(category: cat), animated: true)
            done(true)
        }
        edit.backgroundColor = Theme.navyRaised

        let delete = UIContextualAction(style: .destructive, title: "Delete") { _, _, done in
            CategoryStore.shared.delete(cat)
            done(true)
        }
        delete.backgroundColor = Theme.danger

        return UISwipeActionsConfiguration(actions: [delete, edit])
    }
}

// MARK: - CategoryRow

private final class CategoryRow: UITableViewCell {
    static let id = "CategoryRow"

    private let icon  = UILabel()
    private let name  = UILabel()
    private let badge = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = Theme.navyCard
        selectionStyle = .none

        icon.font = .systemFont(ofSize: 24)
        name.font = Theme.body(15)
        name.textColor = Theme.ivory
        badge.font = Theme.label(10)
        badge.textColor = Theme.gold
        badge.text = "CUSTOM"

        let row = UIStackView(axis: .horizontal, spacing: 14, alignment: .center)
        row.translatesAutoresizingMaskIntoConstraints = false
        [icon, name, UIView(), badge].forEach { row.addArrangedSubview($0) }
        contentView.addSubview(row)
        row.pin(to: contentView, insets: UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(_ cat: Category) {
        icon.text = cat.symbol
        name.text = cat.label
        badge.isHidden = cat.isBuiltIn
    }
}

// MARK: - CategoryEditSheet

final class CategoryEditSheet: UIViewController {

    private let category: Category?
    private let emojiField = StyledField(placeholder: "Emoji (e.g. 🎯)")
    private let nameField  = StyledField(placeholder: "Category name")
    private let saveBtn    = GoldButton(title: "Save")

    // Suggested emojis for quick pick
    private let suggestions = ["🎯","🎨","🎵","🏋️","💡","🔬","🌍","📝","🤝","💰","🎭","🌱","🔧","📊","🎮"]

    init(category: Category?) {
        self.category = category
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .formSheet
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy

        if let cat = category {
            emojiField.text = cat.symbol
            nameField.text  = cat.label
        }

        let titleLbl = UILabel()
        titleLbl.text = category == nil ? "New Category" : "Edit Category"
        titleLbl.font = Theme.title(18)
        titleLbl.textColor = Theme.ivory

        let emojiLbl = sectionLabel("Icon (emoji)")
        let nameLbl  = sectionLabel("Name")

        // Suggestion chips
        let suggRow = makeSuggestionRow()

        let stack = UIStackView(axis: .vertical, spacing: 16)
        stack.translatesAutoresizingMaskIntoConstraints = false
        [titleLbl, emojiLbl, emojiField, suggRow, nameLbl, nameField, saveBtn]
            .forEach { stack.addArrangedSubview($0) }

        view.addSubview(stack)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: safe.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
        saveBtn.heightAnchor.constraint(equalToConstant: Theme.scale(50)).isActive = true
        saveBtn.addTarget(self, action: #selector(commit), for: .touchUpInside)

        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:)))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text.uppercased()
        l.font = Theme.label(11)
        l.textColor = Theme.gold
        return l
    }

    private func makeSuggestionRow() -> UIScrollView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.heightAnchor.constraint(equalToConstant: 40).isActive = true

        var x: CGFloat = 0
        for emoji in suggestions {
            let btn = UIButton(type: .system)
            btn.setTitle(emoji, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 22)
            btn.frame = CGRect(x: x, y: 0, width: 40, height: 40)
            btn.addTarget(self, action: #selector(pickEmoji(_:)), for: .touchUpInside)
            scroll.addSubview(btn)
            x += 44
        }
        scroll.contentSize = CGSize(width: x, height: 40)
        return scroll
    }

    @objc private func pickEmoji(_ btn: UIButton) {
        emojiField.text = btn.title(for: .normal)
    }

    @objc private func commit() {
        let emoji = (emojiField.text ?? "").trimmingCharacters(in: .whitespaces)
        let name  = (nameField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { shake(nameField); return }
        let symbol = emoji.isEmpty ? "📌" : String(emoji.prefix(2))

        if let cat = category {
            CategoryStore.shared.update(cat, label: name, symbol: symbol)
        } else {
            CategoryStore.shared.add(label: name, symbol: symbol)
        }
        dismiss(animated: true)
    }

    private func shake(_ v: UIView) {
        let a = CAKeyframeAnimation(keyPath: "position.x")
        a.values = [0, -8, 8, -6, 6, 0]; a.keyTimes = [0, 0.15, 0.35, 0.55, 0.75, 1]
        a.duration = 0.4; a.isAdditive = true
        v.layer.add(a, forKey: nil)
    }
}
