import UIKit

final class HeatmapView: UIView {

    static let preferredHeight: CGFloat = Theme.isIpad ? 130 : 100

    private var heatmap: [Date: Int] = [:]
    private let cellSize: CGFloat    = Theme.isIpad ? 14 : 11
    private let cellGap: CGFloat     = 2

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.navyCard
        layer.cornerRadius = Theme.radius
        clipsToBounds = true
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(with map: [Date: Int]) {
        heatmap = map
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let year = cal.component(.year, from: today)

        // Find Jan 1 of current year
        var comps = DateComponents()
        comps.year = year; comps.month = 1; comps.day = 1
        guard let jan1 = cal.date(from: comps) else { return }

        let weekday = cal.component(.weekday, from: jan1) - 1  // 0=Sun
        let step = cellSize + cellGap
        let totalDays = cal.range(of: .day, in: .year, for: jan1)?.count ?? 365

        let xPad: CGFloat = 8
        let yPad: CGFloat = 16

        // Month labels
        for m in 1...12 {
            var mc = DateComponents(); mc.year = year; mc.month = m; mc.day = 1
            guard let mDate = cal.date(from: mc) else { continue }
            let dayOfYear = cal.ordinality(of: .day, in: .year, for: mDate) ?? 1
            let col = (dayOfYear - 1 + weekday) / 7
            let x = xPad + CGFloat(col) * step
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedDigitSystemFont(ofSize: 8, weight: .regular),
                .foregroundColor: Theme.ivoryDim
            ]
            let f = DateFormatter(); f.dateFormat = "MMM"
            NSAttributedString(string: f.string(from: mDate), attributes: attrs)
                .draw(at: CGPoint(x: x, y: yPad - 12))
        }

        // Cells
        let maxCount = max(1, heatmap.values.max() ?? 1)
        for day in 0..<totalDays {
            guard let date = cal.date(byAdding: .day, value: day, to: jan1) else { continue }
            let col = (day + weekday) / 7
            let row = (day + weekday) % 7
            let x = xPad + CGFloat(col) * step
            let y = yPad + CGFloat(row) * step

            let count = heatmap[cal.startOfDay(for: date)] ?? 0
            let intensity = CGFloat(count) / CGFloat(maxCount)
            let color: UIColor
            if count == 0 {
                color = Theme.navyRaised
            } else if intensity < 0.5 {
                color = Theme.goldDim.withAlphaComponent(0.6)
            } else {
                color = Theme.gold.withAlphaComponent(0.5 + intensity * 0.5)
            }
            ctx.setFillColor(color.cgColor)
            let r = CGRect(x: x, y: y, width: cellSize, height: cellSize)
            UIBezierPath(roundedRect: r, cornerRadius: 2).fill()
        }
    }
}
