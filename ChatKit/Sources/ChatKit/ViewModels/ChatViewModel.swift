//
//  File.swift
//  ChatKit
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import Foundation
import Combine

@available(macOS 10.15, *)
@MainActor
public final class ChatViewModel: ObservableObject {

    public private(set) var messages: [ChatMessage] = []
    public var inputText: String = ""
    public private(set) var isSending: Bool = false
    public private(set) var errorMessage: String?

    private let service: StreamingResponseService
    private var streamingTask: Task<Void, Never>?

    public init(service: StreamingResponseService = MockStreamingResponseService()) {
        self.service = service
    }

    /// Sends the current `inputText` as a user message, then kicks off a
    /// streamed assistant reply.
    public func sendMessage() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSending else { return }

        errorMessage = nil
        messages.append(ChatMessage(sender: .user, text: trimmed))
        inputText = ""

        streamAssistantResponse(for: trimmed)
    }

    /// Cancels an in-flight streaming response, if any.
    public func cancelStreaming() {
        streamingTask?.cancel()
        streamingTask = nil
        isSending = false
    }

    // MARK: - Private

    private func streamAssistantResponse(for prompt: String) {
        isSending = true

        var assistantMessage = ChatMessage(sender: .assistant, text: "", isStreaming: true)
        messages.append(assistantMessage)

        streamingTask = Task { [service] in
            do {
                for try await chunk in service.streamResponse(for: prompt) {
                    guard !Task.isCancelled else { break }
                    assistantMessage.text += chunk
                    self.replace(assistantMessage)
                }
            } catch {
                self.errorMessage = "Couldn't get a response. Please try again."
            }

            assistantMessage.isStreaming = false
            self.replace(assistantMessage)
            self.isSending = false
        }
    }

    private func replace(_ message: ChatMessage) {
        guard let index = messages.firstIndex(where: { $0.id == message.id }) else { return }
        messages[index] = message
    }
}

