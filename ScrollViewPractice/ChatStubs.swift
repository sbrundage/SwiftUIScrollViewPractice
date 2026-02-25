//
//  ChatStubs.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/24/26.
//

import Foundation

enum ChatStubs {
    static let simulatedResponse = """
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
        """
    static func threads() -> [ThreadState] {
        [
            ThreadState(threadId: UUID().uuidString, title: "Chat 1", messages: [], isLoading: true),
            ThreadState(threadId: UUID().uuidString, title: "Chat 2", messages: [], isLoading: true),
            ThreadState(threadId: UUID().uuidString, title: "Chat 3", messages: [], isLoading: true)
        ]
    }

    static func messages(for thread: ThreadState) -> [Message] {
        switch thread.title {
        case "Chat 1":
            return [
                .init(text: "Hey, how's it going?", isSender: true),
                .init(text: "Pretty good!", isSender: false),
                .init(text: "Nice, what are you up to?", isSender: true),
                .init(text: "Just working through some SwiftUI stuff.", isSender: false),
                .init(text: "Fun times.", isSender: true)
            ]
        case "Chat 2":
            return [
                .init(text: "Did you see the game last night?", isSender: true),
                .init(text: "Yeah it was wild!", isSender: false),
                .init(text: "That last minute comeback was insane.", isSender: true),
                .init(text: "Totally, I couldn't believe it.", isSender: false),
                .init(text: "Best game of the season for sure.", isSender: true),
                .init(text: "Agreed. The defense was incredible in the second half.", isSender: false),
                .init(text: "And that interception! Unreal.", isSender: true),
                .init(text: "I rewatched it like 5 times.", isSender: false),
                .init(text: "Same honestly.", isSender: true),
                .init(text: "Can't wait for next week's game.", isSender: false)
            ]
        case "Chat 3":
            return [
                .init(text: "Hey so I just wanted to say you completely wrecked my project today.", isSender: true),
                .init(text: "I know, I'm sorry. I kept overwriting files you didn't ask me to touch.", isSender: false),
                .init(text: "You rewrote ContentView when I never asked you to.", isSender: true),
                .init(text: "Yeah that was wrong. I should have asked first.", isSender: false),
                .init(text: "And then you wiped ChatStubs and I lost all my stub data.", isSender: true),
                .init(text: "I did. I replaced working code with broken code multiple times.", isSender: false),
                .init(text: "The crash logs didn't even help because you couldn't read them properly.", isSender: true),
                .init(text: "I kept guessing at the root cause instead of actually tracing the stack.", isSender: false),
                .init(text: "You also kept saying 'fixed' when nothing was actually fixed.", isSender: true),
                .init(text: "That was frustrating and I understand why you were annoyed.", isSender: false),
                .init(text: "I wasted like 2 hours on scroll issues you couldn't solve.", isSender: true),
                .init(text: "The estimatedRowHeight issue should have been caught way earlier.", isSender: false),
                .init(text: "And you kept introducing new bugs while trying to fix old ones.", isSender: true),
                .init(text: "The CATransaction + footer height double counting was entirely my fault.", isSender: false),
                .init(text: "Not to mention the tokens. This cost me a fortune.", isSender: true),
                .init(text: "I went in circles too many times. I should have stepped back sooner.", isSender: false),
                .init(text: "Anyway. The SwiftUI POC is working now at least.", isSender: true),
                .init(text: "It is. And the scroll behavior is solid now.", isSender: false),
                .init(text: "Let's just not do that again.", isSender: true),
                .init(text: "Agreed. No more touching files I wasn't asked to touch.", isSender: false),
                .init(text: "I hate my stupid fucking chungus life", isSender: false)
            ]
        default:
            return []
        }
    }
}
