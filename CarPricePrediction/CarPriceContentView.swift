//
//  ContentView.swift
//  CarPricePrediction
//
//  Created by Kishor Pahalwani on 20/02/26.
//

import SwiftUI

struct CarPriceContentView: View {
    @StateObject private var vm = CarPriceViewModel()
    @State private var showResult = false

    var body: some View {
        NavigationView {
            Form {
                // ── Car Details ──────────────────────────────────────
                Section(header: Label("Car Details", systemImage: "car.fill")) {

                    // Year
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Year of Manufacture: \(vm.carInput.year)")
                            .font(.subheadline)
                        Slider(
                            value: Binding(
                                get: { Double(vm.carInput.year) },
                                set: { vm.carInput.year = Int($0) }
                            ),
                            in: 2000...2025, step: 1
                        )
                        .accentColor(.blue)
                    }

                    // KM Driven
                    VStack(alignment: .leading, spacing: 4) {
                        Text("KM Driven: \(vm.carInput.kmDriven.formattedKM)")
                            .font(.subheadline)
                        Slider(
                            value: Binding(
                                get: { Double(vm.carInput.kmDriven) },
                                set: { vm.carInput.kmDriven = Int($0) }
                            ),
                            in: 0...200000, step: 1000
                        )
                        .accentColor(.orange)
                    }

                    // Engine CC
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Engine CC: \(vm.carInput.engineCC) cc")
                            .font(.subheadline)
                        Slider(
                            value: Binding(
                                get: { Double(vm.carInput.engineCC) },
                                set: { vm.carInput.engineCC = Int($0) }
                            ),
                            in: 600...5000, step: 100
                        )
                        .accentColor(.green)
                    }

                    // Mileage
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mileage: \(vm.carInput.mileageKmpl, specifier: "%.1f") km/l")
                            .font(.subheadline)
                        Slider(
                            value: $vm.carInput.mileageKmpl,
                            in: 5...40, step: 0.5
                        )
                        .accentColor(.purple)
                    }
                }

                // ── Fuel & Transmission ──────────────────────────────
                Section(header: Label("Fuel & Transmission", systemImage: "fuelpump.fill")) {

                    Picker("Fuel Type", selection: $vm.carInput.fuelType) {
                        ForEach(FuelType.allCases) { fuel in
                            Text(fuel.rawValue).tag(fuel)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Transmission", selection: $vm.carInput.transmission) {
                        ForEach(TransmissionType.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // ── Brand & Ownership ────────────────────────────────
                Section(header: Label("Brand & Ownership", systemImage: "person.fill")) {

                    Picker("Brand Tier", selection: $vm.carInput.brandTier) {
                        ForEach(BrandTier.allCases) { b in
                            Text(b.rawValue).tag(b)
                        }
                    }

                    Picker("Number of Owners", selection: $vm.carInput.owner) {
                        Text("1st Owner").tag(1)
                        Text("2nd Owner").tag(2)
                        Text("3rd Owner").tag(3)
                        Text("4th+ Owner").tag(4)
                    }
                }

                // ── Predict Button ────────────────────────────────────
                Section {
                    Button(action: {
                        vm.predict()
                        showResult = true
                    }) {
                        HStack {
                            Spacer()
                            if vm.isLoading {
                                ProgressView()
                                    .padding(.trailing, 8)
                                Text("Predicting…")
                            } else {
                                Image(systemName: "indianrupeesign.circle.fill")
                                    .font(.system(size: 20))
                                Text("Predict Price")
                                    .font(.headline)
                            }
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(vm.isLoading)
                }

                // ── Result ────────────────────────────────────────────
                if let price = vm.predictedPrice {
                    Section(header: Label("Estimated Price", systemImage: "indianrupeesign")) {
                        VStack(spacing: 16) {
                            // Main price
                            VStack(spacing: 4) {
                                Text("₹ \(price, specifier: "%.2f") Lakhs")
                                    .font(.system(size: 36, weight: .bold, design: .rounded))
                                    .foregroundColor(.blue)
                                Text("≈ ₹ \(Int(price * 100_000).formattedINR)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 16))

                            // Price range
                            HStack {
                                PriceRangeTag(label: "Low",  value: price * 0.9,  color: .green)
                                Spacer()
                                PriceRangeTag(label: "High", value: price * 1.1, color: .red)
                            }

                            Text("Price may vary ±10% based on condition, location & market")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.vertical, 8)
                    }
                }

                // ── Error ─────────────────────────────────────────────
                if let error = vm.errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("🚗 Car Price Predictor")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Price Range Tag
struct PriceRangeTag: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption.bold())
                .foregroundColor(color)
            Text("₹\(value, specifier: "%.1f")L")
                .font(.subheadline.bold())
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Int Formatters
extension Int {
    var formattedKM: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return (formatter.string(from: NSNumber(value: self)) ?? "\(self)") + " km"
    }
    var formattedINR: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

#Preview {
    CarPriceContentView()
}
