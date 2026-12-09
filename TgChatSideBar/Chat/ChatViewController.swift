//
//  ChatViewController.swift
//  TgChatSideBar
//

import UIKit

/// 占位的 chat 页。
///
/// 它里面装的是一个**真的滚动视图**、塞满假气泡，而不是一张静态图——因为这个 demo
/// 里一半的手势工作就是 SGB 和纵向滚动如何共存，静态占位会让那类 bug 藏起来。
final class ChatViewController: UIViewController {

    let chat: Chat

    private let tableView = UITableView(frame: .zero, style: .plain)

    /// 只有气泡参与换 chat 的动画，页头不动。
    var switchContentView: UIView { tableView }

    private let header = ChatPageHeaderView()

    /// 从容器的安全区捕获——见 `ChatListViewController` 里的说明。这一页会横向
    /// 平移，所以它自己的 `safeAreaInsets` 拿来布局是没用的。
    var contentInsets: UIEdgeInsets = .zero {
        didSet {
            guard contentInsets != oldValue else { return }
            view.setNeedsLayout()
        }
    }

    init(chat: Chat) {
        self.chat = chat
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported - this project uses no storyboards")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .secondarySystemBackground

        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 66
        tableView.register(BubbleCell.self, forCellReuseIdentifier: BubbleCell.reuseIdentifier)
        view.addSubview(tableView)

        view.addSubview(header)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let bounds = view.bounds
        let headerHeight = contentInsets.top + ChatPageHeaderView.contentHeight
        header.frame = CGRect(x: 0, y: 0, width: bounds.width, height: headerHeight)

        tableView.frame = bounds
        tableView.contentInset = UIEdgeInsets(top: headerHeight + 8, left: 0,
                                              bottom: contentInsets.bottom + 8, right: 0)
        tableView.verticalScrollIndicatorInsets = UIEdgeInsets(top: headerHeight, left: 0,
                                                               bottom: contentInsets.bottom, right: 0)
    }
}

extension ChatViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        chat.bubbles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: BubbleCell.reuseIdentifier,
                                                 for: indexPath) as! BubbleCell
        let row = indexPath.row
        let message = chat.bubbles[row]
        let spacing: CGFloat
        if row == 0 {
            spacing = 0
        } else {
            let sameSender = chat.bubbles[row - 1].isOutgoing == message.isOutgoing
            spacing = sameSender ? 8 : 24
        }
        cell.configure(with: message, spacingBefore: spacing)
        return cell
    }
}
