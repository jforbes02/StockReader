//
//  DetectionSmoother.swift
//  stockreaderapp
//

// Stops the label from blinking by letting recent frames vote,
// instead of trusting every single frame on its own
struct DetectionSmoother {
    private var recent: [String?] = []  // last few results, nil = nothing detected
    private(set) var current: String?

    private let windowSize = 20   // frames that get a vote
    private let votesToShow = 12  // votes needed before a company appears
    private let votesToKeep = 5   // votes needed for it to stay on screen

    mutating func add(_ label: String?) -> String? {
        recent.append(label)
        if recent.count > windowSize { recent.removeFirst() }

        // count the votes for each company
        var votes: [String: Int] = [:]
        for case let company? in recent { votes[company, default: 0] += 1 }

        if let winner = votes.first(where: { $0.value >= votesToShow })?.key {
            current = winner
        } else if let shown = current, votes[shown, default: 0] < votesToKeep {
            current = nil
        }
        return current
    }
}
