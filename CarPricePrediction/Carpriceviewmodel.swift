import SwiftUI
import Combine

// MARK: - Input Model
struct CarInput {
    var year: Int = 2020
    var kmDriven: Int = 30000
    var fuelType: FuelType = .petrol
    var transmission: TransmissionType = .manual
    var owner: Int = 1
    var brandTier: BrandTier = .mid
    var engineCC: Int = 1200
    var mileageKmpl: Double = 20.0
}

enum FuelType: String, CaseIterable, Identifiable {
    case petrol = "Petrol"
    case diesel = "Diesel"
    case cng    = "CNG"
    case electric = "Electric"
    var id: String { rawValue }
    var encoded: Double { [.petrol:0,.diesel:1,.cng:2,.electric:3][self]! }
}

enum TransmissionType: String, CaseIterable, Identifiable {
    case manual    = "Manual"
    case automatic = "Automatic"
    var id: String { rawValue }
    var encoded: Double { self == .manual ? 0 : 1 }
}

enum BrandTier: String, CaseIterable, Identifiable {
    case budget  = "Budget (Maruti, Datsun)"
    case mid     = "Mid (Hyundai, Honda, Tata)"
    case premium = "Premium (Toyota, Skoda, VW)"
    case luxury  = "Luxury (BMW, Mercedes, Audi)"
    var id: String { rawValue }
    var value: Double { [.budget:1,.mid:2,.premium:3,.luxury:4][self]! }
}

// MARK: - ViewModel
class CarPriceViewModel: ObservableObject {
    @Published var carInput = CarInput()
    @Published var predictedPrice: Double?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let predictor = CarPricePredictor()

    func predict() {
        isLoading = true
        errorMessage = nil
        predictedPrice = nil

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let result = self.predictor.predict(input: self.carInput)
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let price): self.predictedPrice = price
                case .failure(let err):   self.errorMessage = err.localizedDescription
                }
            }
        }
    }
}

// MARK: - Pure Swift MLP Predictor (no TFLite needed!)
class CarPricePredictor {

    private var weights:    [[[Double]]] = []   // layer weights
    private var biases:     [[Double]]   = []   // layer biases
    private var scalerMean: [Double]     = []
    private var scalerScale:[Double]     = []
    private var isLoaded = false

    init() { loadModel() }

    private func loadModel() {
        guard let path = Bundle.main.path(forResource: "car_price_config", ofType: "json"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            print("❌ car_price_config.json not found")
            return
        }

        scalerMean  = json["mean"]  as? [Double] ?? []
        scalerScale = json["scale"] as? [Double] ?? []

        // Load MLP weights  [[Double]] per layer
        if let rawWeights = json["weights"] as? [[[Double]]],
           let rawBiases  = json["biases"]  as? [[Double]] {
            weights = rawWeights
            biases  = rawBiases
            isLoaded = true
            print("✅ Car price model loaded — \(weights.count) layers")
        } else {
            print("❌ Could not parse weights from JSON")
        }
    }

    // ── Feature vector ────────────────────────────────────────────────────
    private func buildFeatures(_ input: CarInput) -> [Double] {
        [Double(2026 - input.year),
         Double(input.kmDriven),
         input.fuelType.encoded,
         input.transmission.encoded,
         Double(input.owner),
         input.brandTier.value,
         Double(input.engineCC),
         input.mileageKmpl]
    }

    // ── StandardScaler normalize ──────────────────────────────────────────
    private func normalize(_ x: [Double]) -> [Double] {
        guard scalerMean.count == x.count else { return x }
        return zip(zip(x, scalerMean), scalerScale).map { (p, s) in (p.0 - p.1) / s }
    }

    // ── ReLU activation ───────────────────────────────────────────────────
    private func relu(_ x: [Double]) -> [Double] { x.map { max(0, $0) } }

    // ── Forward pass through MLP ──────────────────────────────────────────
    // sklearn coefs_ shape: [n_inputs][n_outputs] per layer
    private func forwardPass(_ input: [Double]) -> Double {
        var activation = input
        for i in 0..<weights.count {
            let layerW  = weights[i]          // [n_inputs][n_outputs]
            let nOutputs = biases[i].count
            var next    = biases[i]           // start with bias

            // For each output neuron k, accumulate weighted sum from all inputs
            for k in 0..<nOutputs {
                for j in 0..<activation.count {
                    next[k] += activation[j] * layerW[j][k]
                }
            }
            // ReLU on hidden layers, identity on output layer
            activation = (i < weights.count - 1) ? relu(next) : next
        }
        return activation.first ?? 0
    }

    func predict(input: CarInput) -> Result<Double, Error> {
        guard isLoaded else {
            return .failure(NSError(domain: "CarPredictor", code: -1,
                userInfo: [NSLocalizedDescriptionKey:
                    "Model not loaded. Make sure car_price_config.json is added to Xcode project."]))
        }
        let features   = buildFeatures(input)
        let normalized = normalize(features)
        let price      = forwardPass(normalized)
        return .success(max(0.5, price))
    }
}
