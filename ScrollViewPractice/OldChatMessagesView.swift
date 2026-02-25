//
//  OldChatMessagesView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI

struct OldChatMessagesView: View {
    @State private var messages: [Message] = []
    @State private var oldMessages: [Message] = []
    @State private var isAnchorVisible: Bool = false
    @State private var isPaginating: Bool = false
    @State private var isResponding: Bool = false
    @State private var scrollViewFrame: CGRect = .zero
    @State private var oldMessageCount: Int = 0
    @State private var newMessageCount: Int = 0
    @State private var scrollPosition: Int? = 1
    
    var body: some View {
        VStack {
            GeometryReader { scrollViewGeo in
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                           
//                            Color.clear
//                                .frame(height: 10)
//                                .background(
//                                    GeometryReader { anchorGeo in
//                                        Color.clear
//                                            .preference(
//                                                key: AnchorFramePreferenceKey.self,
//                                                value: anchorGeo.frame(in: .global)
//                                            )
//                                    }
//                                )
                            
                            // Message List
                            ForEach(messages) { message in
                                ChatMessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                        } //: LazyVStack
                        .scrollTargetLayout() // what this do?
                        .padding(.horizontal, 12)
                    } //: ScrollView
                    .scrollPosition(id: $scrollPosition)
                } //: ScrollViewReader
                .onAppear {
                    self.scrollViewFrame = scrollViewGeo.frame(in: .global)
                }
            } //: GeometryReader
            .onPreferenceChange(AnchorFramePreferenceKey.self) { anchorFrame in
                // Set to false if scrolled away
                guard let anchorFrame else {
                    isAnchorVisible = false
                    return
                }
                
                // Check if anchor is within the scroll view's bounds
                let isVisible = anchorFrame.maxY > scrollViewFrame.minY && anchorFrame.minY < scrollViewFrame.maxY
                
                isAnchorVisible = isVisible
            }
            
            Text("Anchor Visible: \(isAnchorVisible ? "YES" : "NO")")
                .font(.caption)
                .foregroundStyle(isAnchorVisible ? .green : .red)

            Button(action: addOlderMessages) {
                Text(isPaginating ? "Loading..." : "Add Older Messages")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isPaginating ? .gray : (isAnchorVisible ? .purple : .gray))
                    .cornerRadius(10)
            }
            .disabled(!isAnchorVisible || isPaginating)
            .padding(.horizontal, 12)
            
            Button(action: addNewerMessages) {
                Text(isResponding ? "Loading..." : "Add Newer Messages")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isResponding ? .gray : .blue)
                    .cornerRadius(10)
            }
            .disabled(isResponding)
            .padding(.horizontal, 12)
        } //: VStack
        .onAppear {
            setupInitialMessages()
        }
    }
}

private extension OldChatMessagesView {
    func setupInitialMessages() {
        // self.messages = Message.shortArray\
        self.messages = Message.longerArray
    }
    
    func addOlderMessages() {
        guard
            !isPaginating,
            let currentPosition = scrollPosition
        else {
            print("Already paginating or couldn't get scroll position")
            return
        }
        
        isPaginating = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            oldMessageCount += 1
            
            let olderMessages = [
                Message(text: "Old Message #\(oldMessageCount) - First", isSender: false),
                Message(text: "Old Message #\(oldMessageCount) - Second", isSender: true),
                Message(text: "Old Message #\(oldMessageCount) - Third", isSender: false)
            ]
            
            // Insert at the beginning
            messages.insert(contentsOf: olderMessages, at: 0)
            
            // Temporarily restore the old position immediately
            scrollPosition = currentPosition
            
            // Asynchronously adjust the scroll position to account for the new item
            Task { @MainActor in
                // Move the position "up" by the new item's size to stay visually in the same place
                scrollPosition = currentPosition // This may require further refinement based on item height
                // For a simple list, SwiftUI's .scrollTargetLayout() combined with .top anchor
                // when initially adding should keep the visual position correct for the *rest* of the list.
                // The key is that the old position ID still exists and is anchored correctly.
            }
            
            isPaginating = false
        }
    }
    
    func addNewerMessages() {
        guard !isResponding else { return }
        
        isResponding = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            newMessageCount += 1
            
            let newerMessages = [
                Message(text: "New Message #\(newMessageCount) - First", isSender: true),
                Message(text: "New Message #\(newMessageCount) - Second", isSender: false),
                Message(text: "New Message #\(newMessageCount) - Third", isSender: true)
            ]
            
            // Append at the end
            messages.append(contentsOf: newerMessages)
            
            isResponding = false
        }
    }
}


#Preview {
    OldChatMessagesView()
}
