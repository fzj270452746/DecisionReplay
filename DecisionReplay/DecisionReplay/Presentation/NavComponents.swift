import UIKit

// MARK: - HeaderBar

final class HeaderBar: UIView {

    var onMenu: (() -> Void)?
    var onAdd:  (() -> Void)?

    private let menuBtn  = UIButton(type: .system)
    private let titleLbl = UILabel()
    private let addBtn   = UIButton(type: .system)
    private let line     = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.navy
        build()
    }
    required init?(coder: NSCoder) { fatalError() }

    func setTitle(_ t: String) { titleLbl.text = t }

    private func build() {
        let cfg = UIImage.SymbolConfiguration(pointSize: Theme.scale(18), weight: .medium)

        menuBtn.setImage(UIImage(systemName: "line.3.horizontal", withConfiguration: cfg), for: .normal)
        menuBtn.tintColor = Theme.gold
        menuBtn.addTarget(self, action: #selector(menuTap), for: .touchUpInside)

        addBtn.setImage(UIImage(systemName: "plus.circle.fill", withConfiguration: cfg), for: .normal)
        addBtn.tintColor = Theme.gold
        addBtn.addTarget(self, action: #selector(addTap), for: .touchUpInside)

        titleLbl.font = Theme.title(17)
        titleLbl.textColor = Theme.ivory
        titleLbl.textAlignment = .center

        line.backgroundColor = Theme.navyRaised

        [menuBtn, titleLbl, addBtn, line].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            menuBtn.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            menuBtn.centerYAnchor.constraint(equalTo: centerYAnchor),
            menuBtn.widthAnchor.constraint(equalToConstant: 44),
            menuBtn.heightAnchor.constraint(equalToConstant: 44),

            addBtn.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            addBtn.centerYAnchor.constraint(equalTo: centerYAnchor),
            addBtn.widthAnchor.constraint(equalToConstant: 44),
            addBtn.heightAnchor.constraint(equalToConstant: 44),

            titleLbl.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLbl.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLbl.leadingAnchor.constraint(greaterThanOrEqualTo: menuBtn.trailingAnchor, constant: 8),
            titleLbl.trailingAnchor.constraint(lessThanOrEqualTo: addBtn.leadingAnchor, constant: -8),

            line.leadingAnchor.constraint(equalTo: leadingAnchor),
            line.trailingAnchor.constraint(equalTo: trailingAnchor),
            line.bottomAnchor.constraint(equalTo: bottomAnchor),
            line.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    @objc private func menuTap() { onMenu?() }
    @objc private func addTap()  { onAdd?() }
}

// MARK: - NavMenuView

final class NavMenuView: UIView {

    var onSelect: ((NavSection) -> Void)?

    private let stack = UIStackView(axis: .vertical, spacing: 4)
    private let logo  = UILabel()

    init(onSelect: ((NavSection) -> Void)? = nil) {
        self.onSelect = onSelect
        super.init(frame: .zero)
        backgroundColor = Theme.navyCard
        build()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func build() {
        logo.text = "Decision\nReplay"
        logo.font = Theme.title(22)
        logo.textColor = Theme.gold
        logo.numberOfLines = 2
        logo.textAlignment = .left

        let sep = UIView()
        sep.backgroundColor = Theme.navyRaised
        sep.translatesAutoresizingMaskIntoConstraints = false

        [logo, sep, stack].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NavSection.allCases.forEach { section in
            let btn = MenuItemButton(section: section)
            btn.addTarget(self, action: #selector(itemTapped(_:)), for: .touchUpInside)
            btn.tag = section.rawValue
            stack.addArrangedSubview(btn)
        }

        let safe = safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            logo.topAnchor.constraint(equalTo: safe.topAnchor, constant: 24),
            logo.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            logo.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            sep.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 20),
            sep.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            sep.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            sep.heightAnchor.constraint(equalToConstant: 1),

            stack.topAnchor.constraint(equalTo: sep.bottomAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }

    @objc private func itemTapped(_ sender: UIButton) {
        guard let s = NavSection(rawValue: sender.tag) else { return }
        onSelect?(s)
    }
}

private final class MenuItemButton: UIButton {
    init(section: NavSection) {
        super.init(frame: .zero)
        backgroundColor = .clear
        layer.cornerRadius = 12
        clipsToBounds = true

        let cfg = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        let img = UIImage(systemName: section.icon, withConfiguration: cfg)
        let icon = UIImageView(image: img)
        icon.tintColor = Theme.goldDim
        icon.translatesAutoresizingMaskIntoConstraints = false

        let lbl = UILabel()
        lbl.text = section.title
        lbl.font = Theme.body(15)
        lbl.textColor = Theme.ivory
        lbl.translatesAutoresizingMaskIntoConstraints = false

        addSubview(icon)
        addSubview(lbl)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 48),
            icon.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            icon.centerYAnchor.constraint(equalTo: centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 22),
            lbl.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 12),
            lbl.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])

        addTarget(self, action: #selector(pressed), for: .touchDown)
        addTarget(self, action: #selector(released), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }
    required init?(coder: NSCoder) { fatalError() }

    @objc private func pressed()  { backgroundColor = Theme.navyRaised }
    @objc private func released() { UIView.animate(withDuration: 0.2) { self.backgroundColor = .clear } }
}
