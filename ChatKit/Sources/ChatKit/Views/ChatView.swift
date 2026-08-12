//
//  ChatView.swift
//  ChattApp
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import SwiftUI

@available(macOS 11.0, *)
public struct ChatView: View {
    @ObservedObject var viewModel: ChatViewModel

    public init(viewModel: @autoclosure @escaping () -> ChatViewModel = ChatViewModel()) {
        _viewModel = ObservedObject(wrappedValue: viewModel())
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            messageList

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .padding(.horizontal)
                    .padding(.bottom, 4)
            }

            Divider()

            MessageInputView(
                text: $viewModel.inputText,
                isSending: viewModel.isSending,
                onSend: viewModel.sendMessage
            )
        }
        .navigationTitle("Chat")
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.messages) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.messages.last?.text) { _ in
                scrollToBottom(proxy)
            }
            .onChange(of: viewModel.messages.count) { _ in
                scrollToBottom(proxy)
            }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        guard let lastId = viewModel.messages.last?.id else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(lastId, anchor: .bottom)
        }
    }
}

