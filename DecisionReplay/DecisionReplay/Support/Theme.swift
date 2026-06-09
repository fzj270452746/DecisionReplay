import UIKit

enum Theme {
    static let navy      = UIColor(hex: "#0D1B3E")
    static let navyCard  = UIColor(hex: "#1A2A5E")
    static let navyRaised = UIColor(hex: "#243570")
    static let gold      = UIColor(hex: "#C9A84C")
    static let goldDim   = UIColor(hex: "#7A5A0E")
    static let ivory     = UIColor(hex: "#F0EAD6")
    static let ivoryDim  = UIColor(hex: "#A09880")
    static let success   = UIColor(hex: "#4CAF82")
    static let warn      = UIColor(hex: "#E8944A")
    static let danger    = UIColor(hex: "#E05252")

    static let radius: CGFloat  = 16
    static let pad: CGFloat     = 20
    static let isIpad = UIDevice.current.userInterfaceIdiom == .pad

    static func scale(_ v: CGFloat) -> CGFloat { isIpad ? v * 1.3 : v }

    static func title(_ size: CGFloat = 20) -> UIFont {
        .systemFont(ofSize: scale(size), weight: .bold)
    }
    static func body(_ size: CGFloat = 15) -> UIFont {
        .systemFont(ofSize: scale(size), weight: .regular)
    }
    static func mono(_ size: CGFloat = 14) -> UIFont {
        .monospacedDigitSystemFont(ofSize: scale(size), weight: .medium)
    }
    static func label(_ size: CGFloat = 12) -> UIFont {
        .systemFont(ofSize: scale(size), weight: .semibold)
    }
}

extension UIColor {
    convenience init(hex: String) {
        var s = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        var val: UInt64 = 0
        Scanner(string: s).scanHexInt64(&val)
        self.init(
            red:   CGFloat((val >> 16) & 0xFF) / 255,
            green: CGFloat((val >> 8)  & 0xFF) / 255,
            blue:  CGFloat(val         & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension UIView {
    func pin(to view: UIView, insets: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: view.topAnchor, constant: insets.top),
            leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: insets.left),
            trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -insets.right),
            bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -insets.bottom)
        ])
    }

    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }

    @discardableResult
    func rounded(_ r: CGFloat = Theme.radius) -> Self {
        layer.cornerRadius = r
        clipsToBounds = true
        return self
    }
}

extension UIStackView {
    convenience init(axis: NSLayoutConstraint.Axis, spacing: CGFloat = 8,
                     distribution: UIStackView.Distribution = .fill,
                     alignment: UIStackView.Alignment = .fill) {
        self.init()
        self.axis = axis
        self.spacing = spacing
        self.distribution = distribution
        self.alignment = alignment
    }
}

extension Date {
    var yearString: String {
        let f = DateFormatter(); f.dateFormat = "yyyy"; return f.string(from: self)
    }
    var shortString: String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .none; return f.string(from: self)
    }
    static func days(_ n: Int, from base: Date = Date()) -> Date {
        Calendar.current.date(byAdding: .day, value: n, to: base) ?? base
    }
}
