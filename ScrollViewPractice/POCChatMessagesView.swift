//
//  POCChatMessagesView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//
//  Pure SwiftUI POC chat view. No pagination, no UIKit.
//  ScrollViewReader + .id() handles all scrolling.
//

import SwiftUI

struct POCChatMessagesView: View {
    @State private var messageText = ""
    
    @FocusState private var isInputFocused: Bool
    
    @State private var viewModel: ChatViewModel
    
    private let loadingID = "loadingFooter"
    private let maxThreads = 3
    
    private var trimmedText: String {
        messageText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    init(threads: [ThreadState] = []) {
        self._viewModel = State(initialValue: .init(threads: threads))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            let alignments: [Alignment] = [.leading, .center, .trailing]
            
            // Chat Thread Tabs
            HStack {
                if viewModel.fetchingThreads {
                    ProgressView()
                } else {
                    ForEach(0..<3, id: \.self) { index in
                        HStack {
                            if viewModel.threads.indices.contains(index) {
                                Button {
                                    viewModel.selectedThreadIndex = index
                                } label: {
                                    Text(viewModel.threads[index].title)
                                        .frame(width: 104, height: 32)
                                        .foregroundStyle(.white)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6)
                                                .foregroundStyle(index == viewModel.selectedThreadIndex ? .blue.opacity(0.9) : .gray.opacity(0.75))
                                        )
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: alignments[index])
                    }
                }
            } //: HStack
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.messages) { message in
                            ChatMessageBubble(message: message)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .id(message.id)
                        }
                        
                        if viewModel.isResponding {
                            BouncingDotsView()
                                .padding(.vertical, 12)
                                .id(loadingID)
                        }
                    } //: LazyVStack
                } //: ScrollView
                .onAppear {
                    // Scroll to bottom on initial load
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if let lastMessage = viewModel.messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: viewModel.messages.count) { oldCount, newCount in
                    guard
                        newCount > oldCount,
                        newCount - oldCount == 1,
                        let newMessage = viewModel.messages.last
                    else { return }
                    
                    if newMessage.isSender {
                        // handled by isResponding onChange
                    } else {
                        let previousMessage = viewModel.messages[oldCount - 1]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                proxy.scrollTo(previousMessage.id, anchor: .top)
                            }
                        }
                    }
                }
                .onChange(of: viewModel.isResponding) { wasResponding, nowResponding in
                    if nowResponding && !wasResponding {
                        withAnimation {
                            proxy.scrollTo(loadingID, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: viewModel.selectedThreadIndex) { _, _ in
                    // Messages aren't loaded yet, wait for them to populate
                    DispatchQueue.main.async {
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
            }
            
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
                        .foregroundStyle(trimmedText.isEmpty ? .gray : .blue)
                }
                .disabled(trimmedText.isEmpty || viewModel.isResponding)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.bar)
        } //: VStack
        .onAppear {
             viewModel.fetchThreads()
        }
    }
}

// MARK: - Actions

private extension POCChatMessagesView {
    func sendMessage() {
        guard !trimmedText.isEmpty else { return }

        viewModel.sendMessage(trimmedText)
        messageText = ""
        isInputFocused = false
    }
}

#Preview {
    POCChatMessagesView()
}
