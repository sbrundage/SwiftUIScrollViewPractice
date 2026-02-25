//
//  ChatViewModel.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/24/26.
//

import Foundation

// class is preference here right? reference type will be best with triggering ui refreshes?
@Observable
class ThreadState: Identifiable {
    let id: String
    let title: String
    var messages: [Message] = []
    var isLoading: Bool = false
    var isResponding: Bool = false
    
    init(threadId: String, title: String, messages: [Message], isLoading: Bool) {
        self.id = threadId
        self.title = title
        self.messages = messages
        self.isLoading = isLoading
    }
}

@MainActor @Observable
class ChatViewModel {
    private(set) var threads: [ThreadState] = []
    private(set) var fetchingThreads = false
    
    var selectedThreadIndex: Int = 0
    
    var selectedThread: ThreadState? {
        guard threads.indices.contains(selectedThreadIndex) else { return nil }
        return threads[selectedThreadIndex]
    }
    
    var messages: [Message] {
        selectedThread?.messages ?? []
    }
    
    var isResponding: Bool {
        selectedThread?.isResponding ?? false
    }
    
    init(threads: [ThreadState]) {
        self.threads = threads
    }
    
    func fetchThreads() {
        fetchingThreads = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.threads = ChatStubs.threads()
            self.selectedThreadIndex = 0
            self.fetchingThreads = false
            self.fetchThreadMessages()
        }
    }
    
    func sendMessage(_ text: String) {
        guard let thread = selectedThread else { return }
        thread.messages.append(Message(text: text, isSender: true))
        thread.isResponding = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            let response = Message(text: ChatStubs.simulatedResponse, isSender: false)
            thread.messages.append(response)
            thread.isResponding = false
        }
    }
}

private extension ChatViewModel {
    func fetchThreadMessages() {
        for thread in self.threads {
            fetchMessages(for: thread)
        }
    }
    
    func fetchMessages(for thread: ThreadState) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            thread.messages = ChatStubs.messages(for: thread)
            thread.isLoading = false
        }
    }
}
