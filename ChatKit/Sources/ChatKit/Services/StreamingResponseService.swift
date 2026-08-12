//
//  File.swift
//  ChatKit
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import Foundation

/// Abstraction over "something that streams a text response back for a prompt".
///
/// Keeping this as a protocol means the ViewModel never talks to a concrete
/// network client. In a real app you'd add a `URLSessionStreamingService`
/// (or an SSE/WebSocket-backed one) that conforms to this exact interface —
/// the ViewModel and every view would be completely unaffected.
@available(macOS 10.15, *)
public protocol StreamingResponseService: Sendable {
    /// Returns a stream that yields response text incrementally (token/word
    /// by token/word) and finishes when the response is complete.
    func streamResponse(for prompt: String) -> AsyncThrowingStream<String, Error>
}

/// A mock implementation that simulates a network-streamed AI response
/// using `AsyncThrowingStream` + `Task.sleep`, so the whole feature can be
/// built and demoed with no backend.
@available(macOS 10.15, *)
public struct MockStreamingResponseService: StreamingResponseService {

    public init() {}

    public func streamResponse(for prompt: String) -> AsyncThrowingStream<String, Error> {
        let words = Self.responseText(for: prompt)
            .split(separator: " ")
            .map(String.init)

        return AsyncThrowingStream { continuation in
            let task = Task {
                for (index, word) in words.enumerated() {
                    // Randomized delay per "token" to mimic real network jitter.
                    let delay = UInt64.random(in: 40_000_000...140_000_000) // 40–140ms
                    try? await Task.sleep(nanoseconds: delay)

                    if Task.isCancelled {
                        continuation.finish()
                        return
                    }

                    let piece = index == words.count - 1 ? word : word + " "
                    continuation.yield(piece)
                }
                continuation.finish()
            }

            continuation.onTermination = { _ in
                task.cancel()
            }
        }
    }

    private static func responseText(for prompt: String) -> String {
        """
        Thanks for your message! This response is being streamed word by word \
        to simulate a real-time AI reply, similar to how token streaming works \
        over a network connection. You asked about: "\(prompt)". In a production \
        app, this MockStreamingResponseService would be swapped for a real \
        implementation backed by URLSession or an SSE/WebSocket client, without \
        changing anything else in the ChatKit package.
        """
    }
}
