//
//  ChatMessagesView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//

import SwiftUI
import UIKit

struct ChatMessagesView: View {
    var messages: [Message]
    var isPaginating: Bool
    var isResponding: Bool
    var onScrolledToTop: () -> Void

    var body: some View {
        ChatMessagesUIView(
            messages: messages,
            isPaginating: isPaginating,
            isResponding: isResponding,
            onScrolledToTop: onScrolledToTop
        )
    }
}

// MARK: - UIViewRepresentable

struct ChatMessagesUIView: UIViewRepresentable {

    var messages: [Message]
    var isPaginating: Bool
    var isResponding: Bool
    var onScrolledToTop: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UITableView {
        let tableView = UITableView()
        tableView.delegate = context.coordinator
        tableView.dataSource = context.coordinator
        tableView.register(ChatMessageCell.self, forCellReuseIdentifier: ChatMessageCell.reuseID)
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.keyboardDismissMode = .interactive
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        return tableView
    }

    func updateUIView(_ tableView: UITableView, context: Context) {
        let oldCount = context.coordinator.messages.count
        let newCount = messages.count
        let diff = newCount - oldCount

        guard diff != 0 else {
            context.coordinator.parent = self
            tableView.reloadSections(IndexSet(integer: 0), with: .none)
            return
        }

        context.coordinator.parent = self

        if diff > 0 {
            let isInsertAtTop = messages.prefix(diff).map(\.id) != context.coordinator.messages.prefix(diff).map(\.id)

            if isInsertAtTop {
                // INSERT AT TOP: shift contentOffset to prevent jump
                let beforeHeight = tableView.contentSize.height
                let newIndexPaths = (0..<diff).map { IndexPath(row: $0, section: 0) }

                CATransaction.begin()
                CATransaction.setDisableActions(true)
                context.coordinator.messages = messages
                tableView.insertRows(at: newIndexPaths, with: .none)
                tableView.layoutIfNeeded()
                let delta = tableView.contentSize.height - beforeHeight
                tableView.contentOffset.y += delta
                CATransaction.commit()

            } else {
                // APPEND AT BOTTOM: no offset adjustment needed
                let newIndexPaths = (oldCount..<newCount).map { IndexPath(row: $0, section: 0) }
                context.coordinator.messages = messages
                tableView.insertRows(at: newIndexPaths, with: .automatic)
            }
        } else {
            context.coordinator.messages = messages
            tableView.reloadData()
        }
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, UITableViewDataSource, UITableViewDelegate {
        var parent: ChatMessagesUIView
        var messages: [Message] = []

        init(_ parent: ChatMessagesUIView) {
            self.parent = parent
        }

        func numberOfSections(in tableView: UITableView) -> Int { 1 }

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            messages.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: ChatMessageCell.reuseID, for: indexPath) as! ChatMessageCell
            cell.configure(with: messages[indexPath.row])
            return cell
        }

        // MARK: Header — pagination spinner

        func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
            let container = UIView()
            container.backgroundColor = .clear
            guard parent.isPaginating else { return container }
            let spinner = UIActivityIndicatorView(style: .medium)
            spinner.startAnimating()
            spinner.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(spinner)
            NSLayoutConstraint.activate([
                spinner.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                spinner.centerYAnchor.constraint(equalTo: container.centerYAnchor)
            ])
            return container
        }

        func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
            parent.isPaginating ? 44 : 8
        }

        // MARK: Footer — responding spinner

        func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
            let container = UIView()
            container.backgroundColor = .clear
            guard parent.isResponding else { return container }
            let spinner = UIActivityIndicatorView(style: .medium)
            spinner.startAnimating()
            spinner.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(spinner)
            NSLayoutConstraint.activate([
                spinner.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                spinner.centerYAnchor.constraint(equalTo: container.centerYAnchor)
            ])
            return container
        }

        func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
            parent.isResponding ? 44 : 8
        }

        // MARK: Pagination trigger

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if scrollView.contentOffset.y <= 0 {
                parent.onScrolledToTop()
            }
        }
    }
}

// MARK: - ChatMessageCell

final class ChatMessageCell: UITableViewCell {
    static let reuseID = "ChatMessageCell"

    private let bubbleView = UIView()
    private let messageLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        bubbleView.layer.cornerRadius = 16
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.numberOfLines = 0
        messageLabel.font = .systemFont(ofSize: 16)
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with message: Message) {
        messageLabel.text = message.text
        bubbleView.backgroundColor = message.isSender ? .systemBlue : .systemGray5
        messageLabel.textColor = message.isSender ? .white : .label

        // Clear old constraints
        contentView.removeConstraints(contentView.constraints)
        bubbleView.removeConstraints(bubbleView.constraints)

        NSLayoutConstraint.activate([
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 14),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -14),

            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            message.isSender
                ? bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12)
                : bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),

            message.isSender
                ? bubbleView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 60)
                : bubbleView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -60)
        ])
    }
}

#Preview {
    ChatMessagesView(
        messages: Message.longerArray,
        isPaginating: false,
        isResponding: false,
        onScrolledToTop: {}
    )
}
