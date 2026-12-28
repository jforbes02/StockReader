//
//  ContentView.swift
//  stockreaderapp
//
//  Created by Justin Forbes on 10/6/26.
//

// So this app has a single purpose so I think it only needs one to max 3 views?
import SwiftUI
import AVFoundation

struct ContentView: View {
    
    // Value that triggers jump to camera screen
    @State private var isCameraView = false
    
    var body: some View {
        NavigationStack{
            VStack(spacing: 12){
                Image(systemName: "camera")
                    .font(.system(size: 48))
                    .foregroundStyle(.red)
                Text("Welcome!")
                    .font(.largeTitle.bold())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .safeAreaInset(edge: .bottom){
                Button("Start Camera"){
                    isCameraView = true
                }
                .navigationDestination(isPresented: $isCameraView) {
                    CameraView()
                }
                .tint(.gray)
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                .padding()
            }
        }
    }
}

struct CameraView: View {
    @StateObject private var camera = CameraManager()
    @StateObject private var stocks = StockStore()

    var body: some View {
        ZStack {
            switch camera.authStatus {
            case .authorized:
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
            case .denied, .restricted:
                VStack {
                    Text("Camera access is disabled")
                    Button("Allow Camera Access") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            default:
                ProgressView()
            }
        }
        .safeAreaInset(edge: .top) {
            if let company = camera.detectedCompany {
                VStack {
                    Text(company)
                        .font(.headline)
                    if let prices = stocks.prices[company], let latest = prices.first {
                        Text(latest.close, format: .currency(code: "USD"))
                            .font(.title.bold())
                        Text("Close on \(latest.date)")
                            .font(.caption)
                        PriceChart(prices: prices)
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .onAppear { camera.checkAuth() }
        .onChange(of: camera.detectedCompany) { _, company in
            if let company {
                Task { await stocks.load(company) }
            }
        }
    }
}

#Preview {
    ContentView()
}
