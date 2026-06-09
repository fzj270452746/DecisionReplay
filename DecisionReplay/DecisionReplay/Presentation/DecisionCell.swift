import UIKit

final class DecisionCell: UICollectionViewListCell {
    static let id = "DecisionCell"

    private let categoryDot = UIView()
    private let accentBar   = UIView()
    private let categoryLbl = UILabel()
    private let titleLbl    = UILabel()
    private let dateLbl     = UILabel()
    private let statusBadge = StatusBadge()
    private let card        = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.navy
        contentView.backgroundColor = Theme.navy
        build()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func build() {
        card.backgroundColor = Theme.navyCard
        card.layer.cornerRadius = Theme.radius
        card.clipsToBounds = true
        card.translatesAutoresizingMaskIntoConstraints = false

        accentBar.layer.cornerRadius = 2
        accentBar.translatesAutoresizingMaskIntoConstraints = false

        categoryLbl.font = Theme.label(11)
        categoryLbl.textColor = Theme.ivoryDim
        categoryLbl.translatesAutoresizingMaskIntoConstraints = false

        titleLbl.font = Theme.title(16)
        titleLbl.textColor = Theme.ivory
        titleLbl.numberOfLines = 2
        titleLbl.translatesAutoresizingMaskIntoConstraints = false

        dateLbl.font = Theme.mono(11)
        dateLbl.textColor = Theme.ivoryDim
        dateLbl.translatesAutoresizingMaskIntoConstraints = false

        statusBadge.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(card)
        card.addSubviews(accentBar, categoryLbl, titleLbl, dateLbl, statusBadge)

        let p = Theme.pad
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: p),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -p),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            accentBar.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            accentBar.topAnchor.constraint(equalTo: card.topAnchor),
            accentBar.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            accentBar.widthAnchor.constraint(equalToConstant: 4),

            categoryLbl.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            categoryLbl.leadingAnchor.constraint(equalTo: accentBar.trailingAnchor, constant: 14),

            titleLbl.topAnchor.constraint(equalTo: categoryLbl.bottomAnchor, constant: 4),
            titleLbl.leadingAnchor.constraint(equalTo: accentBar.trailingAnchor, constant: 14),
            titleLbl.trailingAnchor.constraint(equalTo: statusBadge.leadingAnchor, constant: -8),

            statusBadge.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            statusBadge.centerYAnchor.constraint(equalTo: card.centerYAnchor),

            dateLbl.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 10),
            dateLbl.leadingAnchor.constraint(equalTo: accentBar.trailingAnchor, constant: 14),
            dateLbl.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])
    }

    func configure(with d: Decision) {
        categoryLbl.text = d.category.symbol + " " + d.category.label.uppercased()
        titleLbl.text    = d.title
        dateLbl.text     = d.createdAt.shortString

        if d.isReviewDue {
            accentBar.backgroundColor = Theme.warn
            statusBadge.set(.due)
        } else if d.reflection != nil {
            accentBar.backgroundColor = Theme.success.withAlphaComponent(0.6)
            statusBadge.set(.reviewed)
        } else {
            accentBar.backgroundColor = Theme.goldDim
            statusBadge.set(.sealed(d.daysUntilReview))
        }
    }
}

// MARK: - StatusBadge

private final class StatusBadge: UIView {
    enum State { case sealed(Int), reviewed, due }

    private let lbl = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 8
        clipsToBounds = true
        lbl.font = Theme.label(10)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            lbl.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            lbl.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            lbl.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            widthAnchor.constraint(greaterThanOrEqualToConstant: 60)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func set(_ state: State) {
        switch state {
        case .sealed(let days):
            backgroundColor = Theme.navyRaised
            lbl.textColor   = Theme.ivoryDim
            lbl.text        = days == 0 ? "Due soon" : "\(days)d left"
        case .reviewed:
            backgroundColor = Theme.success.withAlphaComponent(0.2)
            lbl.textColor   = Theme.success
            lbl.text        = "Reviewed"
        case .due:
            backgroundColor = Theme.warn.withAlphaComponent(0.2)
            lbl.textColor   = Theme.warn
            lbl.text        = "Review now"
        }
    }
}
