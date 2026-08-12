//
//  MessageBubbleView.swift
//  ChattApp
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import SwiftUI

@available(macOS 11.0, *)
struct MessageBubbleView: View {
    let message: ChatMessage

    private var isUser: Bool { message.sender == .user }

    var body: some View {
        HStack(alignment: .bottom) {
            if isUser { Spacer(minLength: 48) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                bubbleContent
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            if !isUser { Spacer(minLength: 48) }
        }
        .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)
    }

    private var bubbleContent: some View {
        HStack(alignment: .center, spacing: 6) {
            if !message.text.isEmpty {
                Text(message.text)
                    .font(.body)
                    .foregroundColor(isUser ? .white : .primary)
            }
            if message.isStreaming {
                TypingIndicatorView(tintColor: isUser ? .white : .secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(bubbleBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var bubbleBackground: some View {
        Group {
            if isUser {
                Color.accentColor
            } else {
                Color.gray.opacity(0.15)
            }
        }
    }
}
