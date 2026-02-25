//
//  ChatMessageBubble.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI

struct ChatMessageBubble: View {
    let message: Message
    
    var body: some View {
        HStack {
            if message.isSender { Spacer() }
            
            Text(message.text)
                .padding(10)
                .background(bubbleColor)
                .foregroundStyle(.white)
                .cornerRadius(16)
                .frame(maxWidth: 250, alignment: message.isSender ? .trailing : .leading)
            
            if !message.isSender { Spacer() }
        } //: HStack
    }
    
    public var bubbleColor: Color {
        message.isSender ? .blue : .gray
    }
}

#Preview {
    ChatMessageBubble(message: .previewSender)
}
