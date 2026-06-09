import UIKit

final class BranchTreeView: UIView {

    var onSelectDecision: ((Decision) -> Void)?

    private var decisions: [Decision] = []
    private var nodes: [NodeInfo]     = []
    var intrinsicSize: CGSize = CGSize(width: 320, height: 200)

    private struct NodeInfo {
        let decision: Decision
        let center: CGPoint
    }

    private let nodeR: CGFloat       = 26
    private let vSpacing: CGFloat    = 140
    private let hCenter: CGFloat     = 180
    private let branchW: CGFloat     = 100
    private let topPad: CGFloat      = 60

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.navy
        isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
        addGestureRecognizer(tap)
    }
    required init?(coder: NSCoder) { fatalError() }

    func render(decisions: [Decision]) {
        self.decisions = decisions
        nodes = decisions.enumerated().map { i, d in
            NodeInfo(decision: d, center: CGPoint(x: hCenter, y: topPad + CGFloat(i) * vSpacing))
        }
        let h = topPad + CGFloat(max(1, decisions.count)) * vSpacing
        let w = hCenter * 2
        intrinsicSize = CGSize(width: w, height: h)
        frame = CGRect(origin: .zero, size: intrinsicSize)
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        // trunk line
        if nodes.count > 1 {
            ctx.setStrokeColor(Theme.goldDim.cgColor)
            ctx.setLineWidth(2)
            ctx.move(to: CGPoint(x: hCenter, y: nodes.first!.center.y))
            ctx.addLine(to: CGPoint(x: hCenter, y: nodes.last!.center.y))
            ctx.strokePath()
        }

        for info in nodes {
            let d = info.decision
            let center = info.center

            // branch lines for each option
            d.branches.enumerated().forEach { i, branch in
                let total = d.branches.count
                let spread = branchW
                let offset = total == 1 ? CGFloat(0) :
                    CGFloat(i) * spread - (spread * CGFloat(total - 1) / 2)
                let end = CGPoint(x: center.x + offset, y: center.y + 55)
                let chosen = branch.id == d.chosenBranchID

                ctx.setStrokeColor(chosen ? Theme.gold.cgColor : Theme.navyRaised.cgColor)
                ctx.setLineWidth(chosen ? 2.5 : 1.5)
                ctx.setLineDash(phase: 0, lengths: chosen ? [] : [4, 4])
                let cp1 = CGPoint(x: center.x, y: center.y + 25)
                let cp2 = CGPoint(x: end.x, y: end.y - 15)
                ctx.move(to: center)
                ctx.addCurve(to: end, control1: cp1, control2: cp2)
                ctx.strokePath()
                ctx.setLineDash(phase: 0, lengths: [])

                // branch label
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: Theme.label(10),
                    .foregroundColor: chosen ? Theme.gold : Theme.ivoryDim
                ]
                let labelR = CGRect(x: end.x - 44, y: end.y + 2, width: 88, height: 24)
                let str = NSAttributedString(string: branch.text.prefix(12) + (branch.text.count > 12 ? "…" : ""), attributes: attrs)
                str.draw(in: labelR)
            }

            // node circle
            let r = nodeR
            let nodeRect = CGRect(x: center.x - r, y: center.y - r, width: r*2, height: r*2)
            ctx.setFillColor((d.isReviewDue ? Theme.warn : (d.reflection != nil ? Theme.success : Theme.navyCard)).cgColor)
            ctx.addEllipse(in: nodeRect)
            ctx.fillPath()
            ctx.setStrokeColor(Theme.gold.cgColor)
            ctx.setLineWidth(2)
            ctx.addEllipse(in: nodeRect)
            ctx.strokePath()

            // node label (category emoji)
            let emojiAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 16)]
            let emoji = NSAttributedString(string: d.category.symbol, attributes: emojiAttrs)
            let emojiR = CGRect(x: center.x - 10, y: center.y - 11, width: 22, height: 22)
            emoji.draw(in: emojiR)

            // decision title below node
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: Theme.body(11),
                .foregroundColor: Theme.ivory
            ]
            let titleStr = NSAttributedString(string: String(d.title.prefix(20)) + (d.title.count > 20 ? "…" : ""), attributes: titleAttrs)
            let titleW: CGFloat = 140
            titleStr.draw(in: CGRect(x: center.x - titleW/2, y: center.y + r + 4, width: titleW, height: 30))
        }
    }

    @objc private func tapped(_ g: UITapGestureRecognizer) {
        let pt = g.location(in: self)
        for info in nodes {
            if pt.distance(to: info.center) <= nodeR + 8 {
                onSelectDecision?(info.decision)
                return
            }
        }
    }
}

private extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        sqrt(pow(x - other.x, 2) + pow(y - other.y, 2))
    }
}
