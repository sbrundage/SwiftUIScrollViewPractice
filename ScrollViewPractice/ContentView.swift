//
//  ContentView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI

struct AnchorFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect? = nil
    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = nextValue() ?? value
    }
}

struct ContentView: View {
    var body: some View {
        POCChatMessagesView()
    }
}
#Preview {
    ContentView()
}
