//
//  ChatListCell.swift
//  TgChatSideBar
//

import UIKit

/// 列表行始终按整屏宽度布局。聊天页滑过时，头像的缩放由侧栏状态驱动。
final class ChatListCell: UITableViewCell {

    static let reuseIdentifier = "ChatListCell"

    private let avatarView = UIView()
    private let namePlaceholder = UIView()
    private let messagePlaceholder = UIView()
    private let separator = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = .clear
        selectionStyle = .none
        contentView.clipsToBounds = true
        isAccessibilityElement = true
        accessibilityTraits = .button

        avatarView.layer.cornerRadius = SidebarMetrics.avatarSize / 2
        avatarView.clipsToBounds = true
        for placeholder in [avatarView, namePlaceholder, messagePlaceholder] {
            placeholder.backgroundColor = .tertiarySystemFill
            contentView.addSubview(placeholder)
        }
        namePlaceholder.layer.cornerRadius = 5
        messagePlaceholder.layer.cornerRadius = 4

        separator.backgroundColor = .separator
        contentView.addSubview(separator)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported - this project uses no storyboards")
    }

    /// 高亮框压着的那两条边上的 separator 要藏掉，否则会有细线横在框上。由列表
    /// 决定而不是在这里推导：高亮框现在是独立于 cell 的一个覆盖视图，cell 既看不见
    /// 它也看不见自己的邻居。
    var hidesBottomSeparator: Bool = false {
        didSet {
            guard hidesBottomSeparator != oldValue else { return }
            separator.isHidden = hidesBottomSeparator
        }
    }

    /// 侧栏的 `progress`：0 = chat 全屏（列表完全退到后面），1 = 列表全屏。
    var progress: CGFloat = 1 {
        didSet {
            guard progress != oldValue else { return }
            applyAvatarScale()
        }
    }

    /// 随着侧栏进入 peek，头像回到完整大小。
    var peekBlend: CGFloat = 0 {
        didSet {
            guard peekBlend != oldValue else { return }
            applyAvatarScale()
        }
    }

    private func applyAvatarScale() {
        let recededScale = lerp(SidebarMetrics.recededAvatarScale, 1, progress)
        let scale = lerp(recededScale, SidebarMetrics.peekAvatarScale, peekBlend)
        avatarView.transform = CGAffineTransform(scaleX: scale, y: scale)
    }

    // MARK: - 布局

    override func layoutSubviews() {
        super.layoutSubviews()

        let bounds = contentView.bounds
        let inset = SidebarMetrics.cellLeftInset
        let avatar = SidebarMetrics.avatarSize

        // 先把 transform 置回 identity 再设 frame，最后恢复缩放。
        avatarView.transform = .identity
        avatarView.frame = CGRect(x: inset,
                                  y: (bounds.height - avatar) / 2,
                                  width: avatar,
                                  height: avatar)
        let textInset = SidebarMetrics.peekColumnWidth
        let availableWidth = max(0, bounds.width - textInset - inset)
        namePlaceholder.frame = CGRect(x: textInset, y: bounds.midY - 17,
                                       width: min(112, availableWidth * 0.5), height: 16)
        messagePlaceholder.frame = CGRect(x: textInset, y: bounds.midY + 6,
                                          width: min(240, availableWidth * 0.88), height: 12)

        let separatorInset = inset + avatar + SidebarMetrics.cellSeparatorGap
        let hairline = 1 / traitCollection.displayScale
        separator.frame = CGRect(x: separatorInset,
                                y: bounds.height - hairline,
                                width: Swift.max(0, bounds.width - separatorInset),
                                height: hairline)

        applyAvatarScale()
    }
}
