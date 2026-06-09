import UIKit

final class BranchVC: UIViewController {

    private let scroll = UIScrollView()
    private var treeView: BranchTreeView!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy

        treeView = BranchTreeView()
        treeView.onSelectDecision = { [weak self] d in self?.open(d) }

        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.minimumZoomScale = 0.5
        scroll.maximumZoomScale = 2.0
        scroll.delegate = self
        scroll.showsHorizontalScrollIndicator = false
        scroll.showsVerticalScrollIndicator   = false
        view.addSubview(scroll)
        scroll.addSubview(treeView)
        scroll.pin(to: view)

        NotificationCenter.default.addObserver(
            self, selector: #selector(reload), name: .archiveUpdated, object: nil)
        reload()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func reload() {
        let decisions = DecisionArchive.shared.decisions.sorted { $0.createdAt < $1.createdAt }
        treeView.render(decisions: decisions)
        let size = treeView.intrinsicSize
        treeView.frame = CGRect(origin: .zero, size: size)
        scroll.contentSize = size
        let cx = max(0, (scroll.bounds.width - size.width) / 2)
        let cy = max(0, (scroll.bounds.height - size.height) / 2)
        scroll.contentInset = UIEdgeInsets(top: cy, left: cx, bottom: cy, right: cx)
    }

    private func open(_ d: Decision) {
        let vc = CapsuleVC(decision: d)
        let nav = UINavigationController(rootViewController: vc)
        nav.setNavigationBarHidden(true, animated: false)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}

extension BranchVC: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? { treeView }
}
