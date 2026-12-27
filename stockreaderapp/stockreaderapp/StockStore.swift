//
//  StockStore.swift
//  stockreaderapp
//
//  Created by Justin Forbes on 12/27/26.
//

import Foundation
import Combine


// Struct that works with /stock/{company}
struct DayPrice: Decodable{
    let date: String
    let open: Double
    let high: Double
    let low: Double
    let close: Double
}


class StockStore: ObservableObject {
    @Published var prices: [String: [DayPrice]] = [:] //saved results, by company
    private var loading: Set<String> = []
    private let baseURL = "http://Justins-MacBook-Air-2.local:8000" // placeholder
    
    func load(_ company: String) async {
        guard prices[company] == nil, !loading.contains(company), let url = URL(string: "\(baseURL)/stock/\(company)") else { return }
        loading.insert(company)
        defer {loading.remove(company)}
        do {
            let (data, _) = try await URLSession.shared.data(from:url)
            prices[company] = try JSONDecoder().decode([DayPrice].self, from: data)
        } catch {
            print("Stock req failed: \(error)")
        }
    }
}
