//
//  TypingIndicatorView.swift
//  ChattApp
//
//  Created by Gaurav Bhatt on 12/08/26.
//

import SwiftUI

@available(macOS 10.15, *)
struct TypingIndicatorView: View {
    var tintColor: Color = .secondary

    @State private var animating = false

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(tintColor)
                    .frame(width: 5, height: 5)
                    .opacity(animating ? 1 : 0.3)
                    .animation(
                        .easeInOut(duration: 0.6)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.15),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}
