//
//  MessageInputView.swift
//  ChattApp
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import SwiftUI

@available(macOS 11.0, *)
struct MessageInputView: View {
    @Binding var text: String
    let isSending: Bool
    let onSend: () -> Void

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
    }


    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Message", text: $text)
                .textFieldStyle(.plain)
                //.lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            Button(action: onSend) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(canSend ? .accentColor : .gray)
            }
            .disabled(!canSend)
            .animation(.easeInOut(duration: 0.15), value: canSend)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
