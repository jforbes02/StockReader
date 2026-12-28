//
//  PriceChart.swift
//  stockreaderapp
//

import SwiftUI
import Charts

// Line graph of the closing price for each day
struct PriceChart: View {
    let prices: [DayPrice]

    var body: some View {
        // API sends newest first, the graph needs oldest first
        let days = Array(prices.reversed())
        let isUp = (days.last?.close ?? 0) >= (days.first?.close ?? 0)

        Chart(days, id: \.date) { day in
            LineMark(
                x: .value("Date", String(day.date.suffix(5))), // "2026-12-24" -> "12-24"
                y: .value("Close", day.close)
            )
            PointMark(
                x: .value("Date", String(day.date.suffix(5))),
                y: .value("Close", day.close)
            )
        }
        .foregroundStyle(isUp ? .green : .red)
        // zoom in on the price range, starting at $0 would make the line look flat
        .chartYScale(domain: .automatic(includesZero: false))
        .frame(width: 280, height: 120)
    }
}
