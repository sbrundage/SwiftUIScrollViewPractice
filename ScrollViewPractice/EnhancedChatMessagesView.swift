//
//  EnhancedChatMessagesView.swift
//  ScrollViewPractice
//
//  Created by Stephen Brundage on 2/23/26.
//
//  Full-featured chat table view with:
//  - Append at bottom (smooth scroll to new messages)
//  - Insert at top with offset preservation (pagination at scale)
//  - Responding loading view (footer)
//  - Pagination spinner (header via contentInset)
//

import SwiftUI
import UIKit

// MARK: - SwiftUI Wrapper

struct EnhancedChatMessagesView: View {
    var messages: [Message]
    var isPaginating: Bool
    var isResponding: Bool
    var onScrolledToTop: () -> Void

    var body: some View {
        EnhancedChatMessagesUIView(
            messages: messages,
            isPaginating: isPaginating,
            isResponding: isResponding,
            onScrolledToTop: onScrolledToTop
        )
    }
}

// MARK: - UIViewRepresentable

struct EnhancedChatMessagesUIView: UIViewRepresentable {

    var messages: [Message]
    var isPaginating: Bool
    var isResponding: Bool
    var onScrolledToTop: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear

        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.delegate = context.coordinator
        tableView.dataSource = context.coordinator
        tableView.register(ChatBubbleCell.self, forCellReuseIdentifier: ChatBubbleCell.reuseID)
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.keyboardDismissMode = .interactive
        tableView.showsVerticalScrollIndicator = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = UITableView.automaticDimension
        tableView.tableHeaderView = UIView(frame: .zero)
        tableView.tableFooterView = UIView(frame: .zero)
        tableView.tag = 1
        tableView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(tableView)

        let topSpinner = UIActivityIndicatorView(style: .medium)
        topSpinner.tag = 100
        topSpinner.hidesWhenStopped = true
        topSpinner.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(topSpinner)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: container.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            topSpinner.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            topSpinner.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
        ])

        context.coordinator.tableView = tableView
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        guard let tableView = container.viewWithTag(1) as? UITableView else { return }
        let topSpinner = container.viewWithTag(100) as? UIActivityIndicatorView
        let coordinator = context.coordinator

        let oldCount = coordinator.messages.count
        let newCount = messages.count
        let diff = newCount - oldCount
        let wasPaginating = coordinator.lastIsPaginating
        let wasResponding = coordinator.lastIsResponding

        coordinator.parent = self
        coordinator.lastIsPaginating = isPaginating
        coordinator.lastIsResponding = isResponding

        // --- Initial load ---
        if oldCount == 0 && newCount > 0 {
            coordinator.messages = messages
            tableView.reloadData()
            updateTopSpinner(topSpinner, tableView: tableView)
            DispatchQueue.main.async {
                self.scrollToBottom(tableView, animated: false)
            }
            return
        }

        // --- No message change ---
        guard diff != 0 else {
            updateTopSpinnerIfSafe(topSpinner, tableView: tableView, wasPaginating: wasPaginating)

            if isResponding && !wasResponding {
                self.showFooter(tableView: tableView, coordinator: coordinator)
                // Scroll to bottom to show the loading view
                tableView.layoutIfNeeded()
                self.scrollToBottom(tableView, animated: true)
            } else if !isResponding && wasResponding {
                self.hideFooter(tableView: tableView, coordinator: coordinator)
            }
            return
        }

        // --- Messages removed ---
        guard diff > 0 else {
            coordinator.messages = messages
            tableView.reloadData()
            updateTopSpinner(topSpinner, tableView: tableView)
            return
        }

        let isInsertAtTop = messages.prefix(diff).map(\.id) != coordinator.messages.prefix(min(diff, oldCount)).map(\.id)

        if isInsertAtTop {
            // MARK: Insert at top (pagination)
            coordinator.messages = messages
            tableView.reloadData()
            tableView.layoutIfNeeded()

            CATransaction.begin()
            CATransaction.setDisableActions(true)

            let oldInsetTop = tableView.contentInset.top
            topSpinner?.stopAnimating()
            tableView.contentInset.top = 0

            let targetRect = tableView.rectForRow(at: IndexPath(row: diff, section: 0))
            tableView.contentOffset.y = targetRect.origin.y - oldInsetTop

            CATransaction.commit()
            coordinator.hasTriggeredPagination = false

        } else {
            // MARK: Append at bottom
            let isUserSend = messages[oldCount].isSender

            // Use performBatchUpdates so we get a completion callback after layout
            coordinator.messages = messages
            let indexPaths = (oldCount..<newCount).map { IndexPath(row: $0, section: 0) }

            if isUserSend {
                // Show footer before insert so it's included in the layout pass
                self.showFooter(tableView: tableView, coordinator: coordinator)
            } else {
                // Response arrived — hide footer
                self.hideFooter(tableView: tableView, coordinator: coordinator)
            }

            tableView.performBatchUpdates({
                tableView.insertRows(at: indexPaths, with: .none)
            }, completion: { _ in
                updateTopSpinner(topSpinner, tableView: tableView)

                if isUserSend {
                    // After batch update completes, contentSize is accurate — scroll to bottom
                    self.scrollToBottom(tableView, animated: true)
                } else {
                    // Scroll to show the top of the response row at the top of the viewport
                    let responseRow = IndexPath(row: oldCount, section: 0)
                    tableView.scrollToRow(at: responseRow, at: .top, animated: true)
                }
            })
        }
    }

    // MARK: - Helpers

    private func scrollToBottom(_ tableView: UITableView, animated: Bool) {
        let contentHeight = tableView.contentSize.height
        let viewHeight = tableView.bounds.height
        guard contentHeight > viewHeight else { return }
        tableView.setContentOffset(CGPoint(x: 0, y: contentHeight - viewHeight), animated: animated)
    }

    private func showFooter(tableView: UITableView, coordinator: Coordinator) {
        guard coordinator.loadingHostingController == nil else { return }
        let hc = UIHostingController(rootView: BouncingDotsView())
        hc.view.backgroundColor = .clear
        let size = hc.sizeThatFits(in: CGSize(width: tableView.bounds.width, height: .greatestFiniteMagnitude))
        hc.view.frame = CGRect(x: 0, y: 0, width: tableView.bounds.width, height: max(size.height, 44))
        tableView.tableFooterView = hc.view
        coordinator.loadingHostingController = hc
    }

    private func hideFooter(tableView: UITableView, coordinator: Coordinator) {
        guard coordinator.loadingHostingController != nil else { return }
        tableView.tableFooterView = UIView(frame: .zero)
        coordinator.loadingHostingController = nil
    }

    private func updateTopSpinner(_ spinner: UIActivityIndicatorView?, tableView: UITableView) {
        if isPaginating {
            spinner?.startAnimating()
            tableView.contentInset.top = 44
        } else {
            spinner?.stopAnimating()
            tableView.contentInset.top = 0
        }
    }

    private func updateTopSpinnerIfSafe(_ spinner: UIActivityIndicatorView?, tableView: UITableView, wasPaginating: Bool) {
        if isPaginating && !wasPaginating {
            spinner?.startAnimating()
            tableView.contentInset.top = 44
        } else if !isPaginating && !wasPaginating {
            spinner?.stopAnimating()
            tableView.contentInset.top = 0
        }
    }

    // MARK: - Coordinator

    class Coordinator: NSObject, UITableViewDataSource, UITableViewDelegate {
        var parent: EnhancedChatMessagesUIView
        var messages: [Message] = []
        var lastIsPaginating = false
        var lastIsResponding = false
        var hasTriggeredPagination = false
        var loadingHostingController: UIHostingController<BouncingDotsView>?
        weak var tableView: UITableView?

        init(_ parent: EnhancedChatMessagesUIView) {
            self.parent = parent
        }

        func numberOfSections(in tableView: UITableView) -> Int { 1 }

        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            messages.count
        }

        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: ChatBubbleCell.reuseID, for: indexPath) as! ChatBubbleCell
            cell.configure(with: messages[indexPath.row])
            return cell
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if scrollView.contentOffset.y <= 0 {
                guard !hasTriggeredPagination else { return }
                hasTriggeredPagination = true
                parent.onScrolledToTop()
            } else if scrollView.contentOffset.y > 100 {
                hasTriggeredPagination = false
            }
        }
    }
}

// MARK: - Shared Chat Bubble Cell

final class ChatBubbleCell: UITableViewCell {
    static let reuseID = "ChatBubbleCell"

    private let bubbleView = UIView()
    private let messageLabel = UILabel()
    private var bubbleLeading: NSLayoutConstraint?
    private var bubbleTrailing: NSLayoutConstraint?
    private var bubbleMaxLeading: NSLayoutConstraint?
    private var bubbleMaxTrailing: NSLayoutConstraint?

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

        NSLayoutConstraint.activate([
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 14),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -14),
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        bubbleLeading?.isActive = false
        bubbleTrailing?.isActive = false
        bubbleMaxLeading?.isActive = false
        bubbleMaxTrailing?.isActive = false
    }

    func configure(with message: Message) {
        messageLabel.text = message.text
        bubbleView.backgroundColor = message.isSender ? .systemBlue : .systemGray5
        messageLabel.textColor = message.isSender ? .white : .label

        bubbleLeading?.isActive = false
        bubbleTrailing?.isActive = false
        bubbleMaxLeading?.isActive = false
        bubbleMaxTrailing?.isActive = false

        if message.isSender {
            bubbleTrailing = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12)
            bubbleMaxLeading = bubbleView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 60)
            bubbleTrailing?.isActive = true
            bubbleMaxLeading?.isActive = true
        } else {
            bubbleLeading = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12)
            bubbleMaxTrailing = bubbleView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -60)
            bubbleLeading?.isActive = true
            bubbleMaxTrailing?.isActive = true
        }
    }
}

#Preview {
    EnhancedChatMessagesView(
        messages: Message.longerArray,
        isPaginating: false,
        isResponding: false,
        onScrolledToTop: {}
    )
}
