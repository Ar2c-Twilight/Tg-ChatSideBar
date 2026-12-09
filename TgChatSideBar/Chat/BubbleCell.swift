//
//  BubbleCell.swift
//  TgChatSideBar
//

import UIKit

/// 用宽度和模拟行数绘制空白消息气泡。
final class BubbleCell: UITableViewCell {

    static let reuseIdentifier = "BubbleCell"

    private let bubble = BubbleShapeView()
    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!
    private var topConstraint: NSLayoutConstraint!
    private var heightConstraint: NSLayoutConstraint!
    private var widthConstraint: NSLayoutConstraint?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = .clear
        selectionStyle = .none

        bubble.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubble)

        let edgeInset = 12 - BubbleShapeView.tailWidth
        leadingConstraint = bubble.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: edgeInset)
        trailingConstraint = bubble.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -edgeInset)
        heightConstraint = bubble.heightAnchor.constraint(equalToConstant: 0)

        topConstraint = bubble.topAnchor.constraint(equalTo: contentView.topAnchor)
        NSLayoutConstraint.activate([
            topConstraint,
            bubble.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            heightConstraint,
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported - this project uses no storyboards")
    }

    func configure(with message: Chat.Bubble, spacingBefore: CGFloat) {
        topConstraint.constant = spacingBefore
        let verticalPadding: CGFloat = 9
        let lineHeight: CGFloat = 18
        heightConstraint.constant = verticalPadding * 2 + lineHeight * CGFloat(message.lineCount)

        widthConstraint?.isActive = false
        let width = bubble.widthAnchor.constraint(equalTo: contentView.widthAnchor,
                                                  multiplier: 0.75 * message.widthFraction,
                                                  constant: BubbleShapeView.tailWidth)
        width.isActive = true
        widthConstraint = width

        bubble.isOutgoing = message.isOutgoing
        if message.isOutgoing {
            leadingConstraint.isActive = false
            trailingConstraint.isActive = true
        } else {
            trailingConstraint.isActive = false
            leadingConstraint.isActive = true
        }
    }
}

private final class BubbleShapeView: UIView {

    static let tailWidth: CGFloat = 6.5

    override class var layerClass: AnyClass { CAShapeLayer.self }

    var isOutgoing = false {
        didSet {
            guard isOutgoing != oldValue else { return }
            setNeedsLayout()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        let traits = UITraitCollection.systemTraitsAffectingColorAppearance + [UITraitLayoutDirection.self]
        registerForTraitChanges(traits) { (view: BubbleShapeView, _) in
            view.setNeedsLayout()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported - this project uses no storyboards")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let tailOnRight = isOutgoing == (effectiveUserInterfaceLayoutDirection == .leftToRight)
        let color: UIColor = isOutgoing ? .systemBlue : .systemGray5
        let shape = layer as! CAShapeLayer
        CATransaction.withoutAnimations {
            shape.fillColor = color.resolvedColor(with: traitCollection).cgColor
            shape.path = Self.outline(in: bounds.size, tailOnRight: tailOnRight)
        }
    }

    private static func outline(in size: CGSize, tailOnRight: Bool) -> CGPath? {
        let width = size.width
        let bottom = size.height
        let bodyRight = width - tailWidth
        guard bodyRight > 0, bottom > 0 else { return nil }

        let radius = min(21, bodyRight / 2, bottom / 2)
        let tailHeight = min(13, radius)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: radius, y: 0))
        path.addArc(tangent1End: CGPoint(x: bodyRight, y: 0),
                    tangent2End: CGPoint(x: bodyRight, y: bottom), radius: radius)

        // 外沿从侧边弯向尖端，内沿在圆角上方汇入气泡。
        path.addLine(to: CGPoint(x: bodyRight, y: bottom - tailHeight))
        path.addQuadCurve(to: CGPoint(x: width, y: bottom - 0.5),
                          control: CGPoint(x: bodyRight, y: bottom - 3))
        let junction = CGPoint(x: bodyRight - radius * 0.38, y: bottom - radius * 0.22)
        path.addQuadCurve(to: junction,
                          control: CGPoint(x: bodyRight - 1, y: bottom + 0.4))
        path.addQuadCurve(to: CGPoint(x: bodyRight - radius, y: bottom),
                          control: CGPoint(x: bodyRight - radius * 0.64, y: bottom))

        path.addArc(tangent1End: CGPoint(x: 0, y: bottom), tangent2End: .zero, radius: radius)
        path.addArc(tangent1End: .zero, tangent2End: CGPoint(x: bodyRight, y: 0), radius: radius)
        path.closeSubpath()

        if tailOnRight { return path }
        var mirror = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: width, ty: 0)
        return path.copy(using: &mirror)
    }
}
