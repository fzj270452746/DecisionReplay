import UIKit

final class TimelineVC: UIViewController {

    private enum Section: Hashable { case year(Int) }

    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Int, UUID>!
    private var sections: [TimelineComposer.Section] = []

    private let emptyView = EmptyArchiveView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        buildCollection()
        buildDataSource()
        NotificationCenter.default.addObserver(
            self, selector: #selector(reload), name: .archiveUpdated, object: nil)
        reload()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    private func buildCollection() {
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        collectionView.backgroundColor = Theme.navy
        collectionView.register(DecisionCell.self, forCellWithReuseIdentifier: DecisionCell.id)
        collectionView.register(YearHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: YearHeader.id)
        collectionView.delegate = self
        collectionView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 40, right: 0)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        emptyView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubviews(collectionView, emptyView)
        collectionView.pin(to: view)
        emptyView.pin(to: view)
    }

    private func makeLayout() -> UICollectionViewLayout {
        var cfg = UICollectionLayoutListConfiguration(appearance: .plain)
        cfg.backgroundColor = Theme.navy
        cfg.showsSeparators = false
        let layout = UICollectionViewCompositionalLayout.list(using: cfg)
        return layout
    }

    private func buildDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, UUID>(
            collectionView: collectionView
        ) { [weak self] cv, ip, id in
            guard let self,
                  let decision = DecisionArchive.shared.decisions.first(where: { $0.id == id }),
                  let cell = cv.dequeueReusableCell(withReuseIdentifier: DecisionCell.id, for: ip) as? DecisionCell
            else { return UICollectionViewCell() }
            cell.configure(with: decision)
            return cell
        }

        dataSource.supplementaryViewProvider = { [weak self] cv, kind, ip in
            guard kind == UICollectionView.elementKindSectionHeader,
                  let self,
                  let header = cv.dequeueReusableSupplementaryView(
                      ofKind: kind, withReuseIdentifier: YearHeader.id, for: ip) as? YearHeader
            else { return nil }
            let year = self.sections[ip.section].year
            header.configure(year: year)
            return header
        }
    }

    @objc private func reload() {
        sections = TimelineComposer.compose(DecisionArchive.shared.decisions)
        emptyView.isHidden = !sections.isEmpty

        var snap = NSDiffableDataSourceSnapshot<Int, UUID>()
        for s in sections {
            snap.appendSections([s.year])
            snap.appendItems(s.items.map { $0.id }, toSection: s.year)
        }
        dataSource.apply(snap, animatingDifferences: true)
    }
}

extension TimelineVC: UICollectionViewDelegate {
    func collectionView(_ cv: UICollectionView, didSelectItemAt ip: IndexPath) {
        cv.deselectItem(at: ip, animated: true)
        let id = sections[ip.section].items[ip.item].id
        guard let d = DecisionArchive.shared.decisions.first(where: { $0.id == id }) else { return }
        let vc = CapsuleVC(decision: d)
        let nav = UINavigationController(rootViewController: vc)
        nav.setNavigationBarHidden(true, animated: false)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    func collectionView(_ cv: UICollectionView,
                        contextMenuConfigurationForItemAt ip: IndexPath,
                        point: CGPoint) -> UIContextMenuConfiguration? {
        let id = sections[ip.section].items[ip.item].id
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            let del = UIAction(title: "Delete", image: UIImage(systemName: "trash"),
                               attributes: .destructive) { _ in
                DecisionArchive.shared.delete(id)
            }
            return UIMenu(title: "", children: [del])
        }
    }
}

// MARK: - YearHeader

final class YearHeader: UICollectionReusableView {
    static let id = "YearHeader"

    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = Theme.mono(32)
        label.textColor = Theme.gold
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.pad),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(year: Int) { label.text = "\(year)" }
}

// MARK: - EmptyArchiveView

final class EmptyArchiveView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.navy
        let icon = UIImageView(image: UIImage(systemName: "archivebox"))
        icon.tintColor = Theme.goldDim
        icon.contentMode = .scaleAspectFit
        let msg = UILabel()
        msg.text = "No decisions yet.\nTap + to record your first."
        msg.font = Theme.body(16)
        msg.textColor = Theme.ivoryDim
        msg.numberOfLines = 2
        msg.textAlignment = .center
        let stack = UIStackView(axis: .vertical, spacing: 16, alignment: .center)
        stack.translatesAutoresizingMaskIntoConstraints = false
        [icon, msg].forEach { stack.addArrangedSubview($0) }
        addSubview(stack)
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 60),
            icon.heightAnchor.constraint(equalToConstant: 60),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -40),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -40)
        ])
    }
    required init?(coder: NSCoder) { fatalError() }
}
