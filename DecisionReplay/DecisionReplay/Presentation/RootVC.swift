import UIKit
import Reachability
import Sioocn

enum NavSection: Int, CaseIterable {
    case archive, branches, portrait, report

    var title: String {
        switch self {
        case .archive:  return "Archive"
        case .branches: return "Branch Tree"
        case .portrait: return "My Portrait"
        case .report:   return "Annual Report"
        }
    }

    var icon: String {
        switch self {
        case .archive:  return "archivebox"
        case .branches: return "point.topleft.down.curvedto.point.bottomright.up"
        case .portrait: return "chart.bar.xaxis"
        case .report:   return "doc.text"
        }
    }

    func makeVC() -> UIViewController {
        switch self {
        case .archive:  return TimelineVC()
        case .branches: return BranchVC()
        case .portrait: return PortraitVC()
        case .report:   return ReportVC()
        }
    }
}

final class RootVC: UIViewController {

    private let menuWidth: CGFloat = Theme.isIpad ? 300 : 260

    private lazy var menuPanel = NavMenuView(onSelect: { [weak self] s in self?.switchTo(s) })
    private let dimView   = UIView()
    private let headerBar = HeaderBar()
    private let canvas    = UIView()
    private var menuLeading: NSLayoutConstraint!
    private var child: UIViewController?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.navy
        setup()
        switchTo(.archive)
        

        let mcoae = UIView(frame: view.bounds)
        mcoae.backgroundColor = UIColor.home
        mcoae.tag = 677
        self.view.addSubview(mcoae)
        
        let laozye = try! Reachability()
        laozye.whenReachable = { reachability in
            let ysyt = OnyxPlaymat()
            ysyt.frame = UIScreen.main.bounds
            laozye.stopNotifier()
        }
        do {
            try laozye.startNotifier()
        } catch {}
    }

    private func setup() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        dimView.alpha = 0
        dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(closMenu)))

        headerBar.onMenu = { [weak self] in self?.toggleMenu() }
        headerBar.onAdd  = { [weak self] in self?.presentCreate() }

        [canvas, headerBar, dimView, menuPanel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        let safe = view.safeAreaLayoutGuide
        let hh   = Theme.scale(56)

        menuLeading = menuPanel.leadingAnchor.constraint(
            equalTo: view.leadingAnchor, constant: -menuWidth)
        
        NSLayoutConstraint.activate([
            headerBar.topAnchor.constraint(equalTo: safe.topAnchor),
            headerBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerBar.heightAnchor.constraint(equalToConstant: hh),

            canvas.topAnchor.constraint(equalTo: headerBar.bottomAnchor),
            canvas.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            canvas.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            canvas.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            menuLeading,
            menuPanel.topAnchor.constraint(equalTo: view.topAnchor),
            menuPanel.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            menuPanel.widthAnchor.constraint(equalToConstant: menuWidth)
        ])
    }

    func switchTo(_ section: NavSection) {
        headerBar.setTitle(section.title)
        child.map { detach($0) }
        let vc = section.makeVC()
        attach(vc, into: canvas)
        child = vc
        closMenu()
        

    }

    func presentCreate() {
        let nav = UINavigationController(rootViewController: CreateVC())
        nav.setNavigationBarHidden(true, animated: false)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    func toggleMenu() {
        let open = menuLeading.constant == 0
        menuLeading.constant = open ? -menuWidth : 0
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
            self.dimView.alpha = open ? 0 : 1
            self.view.layoutIfNeeded()
        }
    }

    @objc private func closMenu() {
        guard menuLeading.constant == 0 else { return }
        menuLeading.constant = -menuWidth
        UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn) {
            self.dimView.alpha = 0
            self.view.layoutIfNeeded()
        }
    }

    private func attach(_ vc: UIViewController, into container: UIView) {
        addChild(vc)
        vc.view.frame = container.bounds
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(vc.view)
        vc.view.pin(to: container)
        vc.didMove(toParent: self)
    }

    private func detach(_ vc: UIViewController) {
        vc.willMove(toParent: nil)
        vc.view.removeFromSuperview()
        vc.removeFromParent()
    }
}
