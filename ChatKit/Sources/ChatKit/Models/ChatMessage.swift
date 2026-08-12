//
//  File.swift
//  ChatKit
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import Foundation

public struct ChatMessage: Identifiable, Equatable {

    public enum Sender: Equatable {
        case user
        case assistant
    }

    public let id: UUID
    public let sender: Sender
    public var text: String
    public let timestamp: Date

    public var isStreaming: Bool

    public init(
        id: UUID = UUID(),
        sender: Sender,
        text: String,
        timestamp: Date = Date(),
        isStreaming: Bool = false
    ) {
        self.id = id
        self.sender = sender
        self.text = text
        self.timestamp = timestamp
        self.isStreaming = isStreaming
    }
}
