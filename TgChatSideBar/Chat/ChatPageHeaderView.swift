//
//  ChatPageHeaderView.swift
//  TgChatSideBar
//

import UIKit

/// 列表和会话共用的固定毛玻璃顶栏。
final class ChatPageHeaderView: UIView {

    static let contentHeight: CGFloat = 44

    private let separator = UIView()

    init(title: String? = nil) {
        super.init(frame: .zero)

        isUserInteractionEnabled = title != nil

        let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
        blurView.frame = bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(blurView)

        if let title {
            let label = UILabel()
            label.text = title
            label.font = .systemFont(ofSize: 17, weight: .semibold)
            label.textAlignment = .center
            label.accessibilityTraits.insert(.header)
            label.translatesAutoresizingMaskIntoConstraints = false
            addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor),
                label.trailingAnchor.constraint(equalTo: trailingAnchor),
                label.bottomAnchor.constraint(equalTo: bottomAnchor),
                label.heightAnchor.constraint(equalToConstant: Self.contentHeight)
            ])
        }

        separator.backgroundColor = .separator
        addSubview(separator)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let pixel = 1 / traitCollection.displayScale
        separator.frame = CGRect(x: 0, y: bounds.height - pixel, width: bounds.width, height: pixel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported - this project uses no storyboards")
    }
}
