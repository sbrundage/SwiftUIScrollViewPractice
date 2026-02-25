//
//  ChatMessagesContainerView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI

struct ChatMessagesContainerView: View {
    @State private var messages: [Message] = []
    @State private var isPaginating: Bool = false
    @State private var isResponding: Bool = false
    @State private var oldMessageCount: Int = 0
    @State private var messageText: String = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            EnhancedChatMessagesView(
                messages: messages,
                isPaginating: isPaginating,
                isResponding: isResponding,
                onScrolledToTop: addOlderMessages
            )

            // MARK: - Input Bar
            HStack(spacing: 8) {
                TextField("Message", text: $messageText, axis: .vertical)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .lineLimit(1...5)
                    .focused($isInputFocused)

                Button(action: sendMessage) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .blue)
                }
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isResponding)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .onAppear {
            messages = Message.longerArray
        }
    }
}

// MARK: - Actions

private extension ChatMessagesContainerView {
    func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        // Append user message
        messages.append(Message(text: text, isSender: true))
        messageText = ""
        isInputFocused = false

        // Simulate API response
        isResponding = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            let response = Message(
                text: """
                Great question! Here's a detailed breakdown of what we're building:

                📋 Overview
                This is a chat application built with SwiftUI and UIKit interop. The architecture uses a UITableView wrapped in UIViewRepresentable for precise scroll control.

                🔑 Key Features
                • Real-time message sending and receiving
                • Smooth scroll-to-bottom on new messages
                • Content-aware positioning (top-pinned vs bottom-anchored)
                • Pagination support for loading older messages at scale
                • Responsive loading indicators

                🖼️ Visual Design
                The chat bubbles follow the iMessage design language with rounded corners, blue sender bubbles, and gray receiver bubbles. The input bar sits at the bottom with a circular send button.

                ⚙️ Technical Details
                The UITableView gives us direct access to contentOffset manipulation which is critical for maintaining scroll position during insert-at-top operations. SwiftUI's ScrollView doesn't expose this API.

                We use CATransaction to batch layout changes atomically, preventing visual jumps when inserting rows. The contentInset approach for spinners keeps them separate from contentSize calculations.

                📱 Performance Considerations
                • Cell reuse via UITableViewCell for memory efficiency
                • Lazy loading through UITableView's built-in virtualization
                • Minimal constraint recreation using stored constraint references
                • Debounced scroll detection to prevent redundant pagination triggers

                🚀 Next Steps
                1. Add typing indicators
                2. Support rich media messages (images, links)
                3. Implement read receipts
                4. Add message reactions
                5. Support message threading

                Let me know if you'd like me to dive deeper into any of these topics! I'm happy to explain the implementation details further.
                """,
                isSender: false
            )
            messages.append(response)
            isResponding = false
        }
    }

    func addOlderMessages() {
        guard !isPaginating else { return }
        isPaginating = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            oldMessageCount += 1
            let olderMessages = [
                Message(text: "Old Message #\(oldMessageCount) - Response", isSender: false),
                Message(text: "Old Message #\(oldMessageCount) - User", isSender: true),
                Message(text: "Old Message #\(oldMessageCount) - Response", isSender: false)
            ]
            messages.insert(contentsOf: olderMessages, at: 0)
            isPaginating = false
        }
    }
}

#Preview {
    ChatMessagesContainerView()
}
