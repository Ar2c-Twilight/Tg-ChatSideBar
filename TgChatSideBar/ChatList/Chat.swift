//
//  Chat.swift
//  TgChatSideBar
//

import CoreGraphics

struct Chat: Identifiable, Equatable {

    struct Bubble {
        let isOutgoing: Bool
        /// 占气泡最大宽度的比例。模拟换行时，气泡先达到最大宽度。
        let widthFraction: CGFloat
        let lineCount: Int
    }

    let id: Int
    let bubbles: [Bubble]

    static func == (lhs: Chat, rhs: Chat) -> Bool {
        lhs.id == rhs.id
    }

    // 首次加载时生成一次，切换会话或复用 cell 时沿用同一份数据。
    static let samples: [Chat] = (0..<15).map { id in
        let bubbles = (0..<20).map { _ in
            let lineCount = Int.random(in: 0..<10) < 6 ? 1 : Int.random(in: 2...4)
            let widthFraction = lineCount == 1 ? CGFloat.random(in: 0.3...1) : 1
            return Bubble(isOutgoing: Bool.random(), widthFraction: widthFraction, lineCount: lineCount)
        }
        return Chat(id: id, bubbles: bubbles)
    }
}
