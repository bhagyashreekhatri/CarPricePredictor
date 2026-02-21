# 🚗 Indian Car Price Predictor

An iOS app that predicts used car prices in India (₹ Lakhs) using a neural network trained on Indian car market data.

## Features
- 🧠 Neural network model (MLP) trained on Indian car data
- 🎛️ Interactive sliders and pickers for car details
- 💰 Predicts price range with low/high estimates
- ⚡ 100% offline — runs entirely in Swift (no TFLite needed!)

## Input Features
| Feature | Options |
|---|---|
| Year | 2000 – 2025 |
| KM Driven | 0 – 200,000 km |
| Fuel Type | Petrol, Diesel, CNG, Electric |
| Transmission | Manual, Automatic |
| Brand Tier | Budget / Mid / Premium / Luxury |
| Engine CC | 600 – 5000 cc |
| Mileage | 5 – 40 km/l |

## Tech Stack
- SwiftUI
- Pure Swift neural network (no dependencies!)
- scikit-learn (Python) for training
- Model exported as JSON weights

## Setup
### Train the Model (Python)
```bash
python3 -m venv venv
source venv/bin/activate
pip install scikit-learn pandas numpy
python3 train_model.py
```
This generates `car_price_config.json`

### Run the iOS App
1. Open `CarPricePrediction.xcodeproj` in Xcode
2. Add `car_price_config.json` to the project
3. Run on simulator or device (iOS 15+)

## Improve Accuracy
Download real data from Kaggle:
- [CarDekho Dataset](https://www.kaggle.com/datasets/nehalbirla/vehicle-dataset-from-cardekho)

## License
MIT
