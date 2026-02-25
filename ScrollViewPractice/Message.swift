//
//  Message.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import Foundation

struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isSender: Bool
    
    static let shortArray: [Message] = [
        Message(text: "Hey! How are you?", isSender: false),
        Message(text: "I'm doing great, thanks!", isSender: true),
        Message(text: "What are you up to today?", isSender: false),
        Message(text: "Just working on some code", isSender: true),
        Message(text: "That sounds interesting", isSender: false),
        Message(text: "It's not", isSender: true)
    ]
    
    static let longerArray: [Message] = [
        Message(text: "Good morning!", isSender: false),
        Message(text: "Morning! How did you sleep?", isSender: true),
        Message(text: "Pretty well, thanks", isSender: false),
        Message(text: "That's great to hear", isSender: true),
        Message(text: "Did you see the game last night?", isSender: false),
        Message(text: "No, I missed it. Who won?", isSender: true),
        Message(text: "The home team won in overtime!", isSender: false),
        Message(text: "Wow, that must have been exciting", isSender: true),
        Message(text: "It really was!", isSender: false),
        Message(text: "Hey! How are you?", isSender: false),
        Message(text: "I'm doing great, thanks!", isSender: true),
        Message(text: "What are you up to today?", isSender: false),
        Message(text: "Just working on some code", isSender: true),
        Message(text: "That sounds interesting", isSender: false),
        Message(text: "It is actually pretty cool", isSender: true),
        Message(text: "What kind of project?", isSender: false),
        Message(text: "Building a chat app", isSender: true),
        Message(text: "Nice! Using SwiftUI?", isSender: false),
        Message(text: "Yes, exactly!", isSender: true),
        Message(text: "That's awesome", isSender: false)
    ]
    
    static let previewSender: Message = Message(text: "This is a preview message for testing", isSender: true)
    static let previewRecipient: Message = Message(text: "This is a preview message for testing", isSender: false)
}
