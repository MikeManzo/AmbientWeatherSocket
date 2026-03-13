//
//  AmbientLastData+Extension.swift
//  AmbientWeatherSocket
//
//  Created by Mike Manzo on 4/5/25.
//

import Foundation

public enum SensorCategory: String, CaseIterable, Comparable, Hashable  {
    case temperature = "Temperature"
    case humidityDewPoint = "Humidity & Dew Point"
    case pressure = "Atmospheric Pressure"
    case wind = "Wind"
    case rainPrecipitation = "Rain/Precipitation"
    case solarUV = "Solar & UV"
    case lightning = "Lightning"
    case soilTemperature = "Soil Temperature"
    case soilMoisture = "Soil Moisture"
    case soilTension = "Soil Tension"
    case leafWetness = "Leaf Wetness"
    case airQuality = "Air Quality"
    case leakDetection = "Leak Detection"
    case relayStatus = "Relay Status"
    case batteryStatus = "Battery Status"
    case agriculturalDerived = "Agricultural/Derived Metrics"
    case metadata = "Device Metadata"
    case unknown = "Unknown" // Fallback
    
    public var iconName: String {
        switch self {
        case .temperature: return "thermometer.high"
        case .humidityDewPoint: return "humidity"
        case .pressure: return "gauge"
        case .wind: return "wind"
        case .rainPrecipitation: return "cloud.rain"
        case .solarUV: return "sun.max"
        case .lightning: return "bolt"
        case .soilTemperature: return "thermometer.and.liquid.waves"
        case .soilMoisture: return "water.waves"
        case .soilTension: return "arrow.trianglehead.pull"
        case .leafWetness: return "water.waves"
        case .airQuality: return "air.purifier"
        case .leakDetection: return "water.waves.and.arrow.trianglehead.down"
        case .relayStatus: return "app.connected.to.app.below.fill"
        case .batteryStatus: return "battery.100percent.bolt"
        case .agriculturalDerived: return "leaf.arrow.trianglehead.clockwise"
        case .metadata: return "info.circle"
        case .unknown: return "questionmark.circle"
        }
    }

    // Define comparison logic for sorting (e.g., alphabetical by raw value)
    public static func < (lhs: SensorCategory, rhs: SensorCategory) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension AmbientLastData {
    /// Groups keys by category, but only includes keys with non-nil values in the `lastData` instance.
    public var availableSensorsbyCategory: [SensorCategory: [String]] {
        // 1. Use Mirror to get property names and values from the instance
        let mirror = Mirror(reflecting: self)

        // 2. Create a dictionary for quick lookup of values by property name
        let dataValues: [String: Any] = Dictionary(uniqueKeysWithValues: mirror.children.compactMap { child in
            guard let label = child.label else { return nil } // Property must have a name
            return (label, child.value)
        })

        // 3. Get all keys defined in the static categories map
        let allDefinedKeys = AmbientLastData.propertyCategories.keys

        // 4. Filter these keys based on the actual values in the `lastData` instance
        let nonNilKeys = allDefinedKeys.filter { key in
            // Find the value for this key in our instance data
            guard let value = dataValues[key] else {
                // This key from propertyCategories isn't actually a property on the instance?
                // This shouldn't happen if propertyCategories matches the struct definition.
                // Decide how to handle: treat as nil (filter out) or assert/log.
                // Filtering out seems reasonable.
                return false
            }
            // Keep the key ONLY if its value is NOT nil
            return !isNil(value)
        }

        // 5. Group the remaining (non-nil) keys by their category
        let grouped = Dictionary(grouping: nonNilKeys) { key in
            // Force unwrap is safe IF nonNilKeys is derived from propertyCategories.keys
            // Otherwise, provide a default like .unknown
            AmbientLastData.propertyCategories[key] ?? .unknown
        }

        return grouped
    }
    
    /// Groups keys by category, including only keys with non-nil values,
    /// and returns the result sorted alphabetically by category and then by key within each category.
    public var availableSensorsbyCategorySorted: [(category: SensorCategory, keys: [String])] { // Return type changed to sorted Array of Tuples
        // 1. Use Mirror to get property names and values from the instance
        let mirror = Mirror(reflecting: self)

        // 2. Create a dictionary for quick lookup of values by property name
        let dataValues: [String: Any] = Dictionary(uniqueKeysWithValues: mirror.children.compactMap { child in
            guard let label = child.label else { return nil } // Property must have a name
            return (label, child.value)
        })

        // 3. Get all keys defined in the static categories map
        let allDefinedKeys = AmbientLastData.propertyCategories.keys

        // 4. Filter these keys based on the actual values in the `lastData` instance
        let nonNilKeys = allDefinedKeys.filter { key in
            guard let value = dataValues[key] else {
                return false // Key from definition not found in instance data
            }
            // Keep the key ONLY if its value is NOT nil
            return !isNil(value)
        }

        // 5. Group the remaining (non-nil) keys by their category
        let groupedUnsorted: [SensorCategory: [String]] = Dictionary(grouping: nonNilKeys) { key in
            AmbientLastData.propertyCategories[key] ?? .unknown
        }

        // 6. Transform the dictionary into a sorted array of tuples
        let sortedResult = groupedUnsorted
            .map { (category, keys) in
                // Create a tuple where the keys array IS sorted alphabetically
                (category: category, keys: keys.sorted())
            }
            .sorted { (tuple1, tuple2) in
                // Sort the array of tuples based on the category name (alphabetically)
                // String(describing:) provides a consistent string representation for sorting enums
                String(describing: tuple1.category) < String(describing: tuple2.category)
            }

        return sortedResult
    }

    public static let propertyCategories: [String: SensorCategory] = [
        // Temperature
        "tempF": .temperature,
        "tempInF": .temperature,
        "feelsLike": .temperature,
        "feelsLikeIn": .temperature, // Indoor 'feels like'
        
        // Humidity & Dew Point
        "humidity": .humidityDewPoint,
        "humidityIn": .humidityDewPoint,
        "dewPoint": .humidityDewPoint,
        "dewPointIn": .humidityDewPoint,
        
        // Pressure
        "baromAbsIn": .pressure,
        "baromRelIn": .pressure,
        
        // Wind
        "windGustMPH": .wind,
        "windDir": .wind,
        "windDirAvg10m": .wind,
        "windSpeedMPH": .wind,
        "maxDailyGust": .wind,
        
        // Rain/Precipitation
        "eventRainIn": .rainPrecipitation,
        "monthlyRainIn": .rainPrecipitation,
        "yearlyRainIn": .rainPrecipitation,
        "dailyRainIn": .rainPrecipitation,
        "weeklyRainIn": .rainPrecipitation,
        "hourlyRainIn": .rainPrecipitation,
        "lastRain": .rainPrecipitation, // Timestamp of last rain
        
        // Solar & UV
        "solarRadiation": .solarUV,
        "uv": .solarUV,
        
        // Lightning
        "lightningHour": .lightning,
        "lightningDistance": .lightning,
        "lightningTime": .lightning,
        "lightningDay": .lightning,
        
        // Soil Temperature (Using a loop/range in reality might be better if adding dynamically)
        "soiltemp1f": .soilTemperature, "soiltemp2f": .soilTemperature, "soiltemp3f": .soilTemperature,
        "soiltemp4f": .soilTemperature, "soiltemp5f": .soilTemperature, "soiltemp6f": .soilTemperature,
        "soiltemp7f": .soilTemperature, "soiltemp8f": .soilTemperature, "soiltemp9f": .soilTemperature,
        "soiltemp10f": .soilTemperature,
        
        // Soil Moisture
        "soilhum1": .soilMoisture, "soilhum2": .soilMoisture, "soilhum3": .soilMoisture,
        "soilhum4": .soilMoisture, "soilhum5": .soilMoisture, "soilhum6": .soilMoisture,
        "soilhum7": .soilMoisture, "soilhum8": .soilMoisture, "soilhum9": .soilMoisture,
        "soilhum10": .soilMoisture,
        
        // Soil Tension
        "soiltens1": .soilTension, "soiltens2": .soilTension,
        "soiltens3": .soilTension, "soiltens4": .soilTension,
        
        // Leaf Wetness
        "leafwetness1": .leafWetness, "leafwetness2": .leafWetness, "leafwetness3": .leafWetness,
        "leafwetness4": .leafWetness, "leafwetness5": .leafWetness, "leafwetness6": .leafWetness,
        "leafwetness7": .leafWetness, "leafwetness8": .leafWetness,
        
        // Air Quality
        "pm25": .airQuality,
        "co2": .airQuality,
        
        // Leak Detection
        "leak1": .leakDetection, "leak2": .leakDetection, "leak3": .leakDetection, "leak4": .leakDetection,
        
        // Relay Status
        "relay1": .relayStatus, "relay2": .relayStatus, "relay3": .relayStatus, "relay4": .relayStatus,
        "relay5": .relayStatus, "relay6": .relayStatus, "relay7": .relayStatus, "relay8": .relayStatus,
        "relay9": .relayStatus, "relay10": .relayStatus,
        
        // Battery Status
        "battIn": .batteryStatus,
        "battRain": .batteryStatus,
        "battLightning": .batteryStatus,
        "battOut": .batteryStatus,
        "batleak1": .batteryStatus, "batleak2": .batteryStatus, "batleak3": .batteryStatus, "batleak4": .batteryStatus,
        "battsm1": .batteryStatus, "battsm2": .batteryStatus, "battsm3": .batteryStatus, "battsm4": .batteryStatus,
        "batt_co2": .batteryStatus,
        "batt_cellgateway": .batteryStatus,
        
        // Agricultural/Derived Metrics
        "gdd": .agriculturalDerived, // Growing Degree Days
        "etos": .agriculturalDerived, // Reference Evapotranspiration Short Crop
        "etrs": .agriculturalDerived, // Reference Evapotranspiration Tall Crop
        
        // Metadata
        "deviceId": .metadata,
        "dateUTC": .metadata, // Timestamp
        "date": .metadata, // Formatted date string
        "tz": .metadata // Timezone
    ]
    
    // Helper function to get category for a property name
    static func category(for propertyName: String) -> SensorCategory {
        return propertyCategories[propertyName] ?? .unknown
    }
    
    //MARK: Soil Temperature Sensors
    var activeSoilTempSensorsF: [(name: String, value: Double)] {
        let allSensors: [(String, Double?)] = [
            ("soiltemp1f", soiltemp1f),
            ("soiltemp2f", soiltemp2f),
            ("soiltemp3f", soiltemp3f),
            ("soiltemp4f", soiltemp4f),
            ("soiltemp5f", soiltemp5f),
            ("soiltemp6f", soiltemp6f),
            ("soiltemp7f", soiltemp7f),
            ("soiltemp8f", soiltemp8f),
            ("soiltemp9f", soiltemp9f),
            ("soiltemp10f", soiltemp10f)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allSensors.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }

    //MARK: Soil Humidity Sensors
    var activeSoilHumiditySensors: [(name: String, value: Int)] {
        let allSensors: [(String, Int?)] = [
            ("soilhum1", soilhum1),
            ("soilhum2", soilhum2),
            ("soilhum3", soilhum3),
            ("soilhum4", soilhum4),
            ("soilhum5", soilhum5),
            ("soilhum6", soilhum6),
            ("soilhum7", soilhum7),
            ("soilhum8", soilhum8),
            ("soilhum9", soilhum8),
            ("soilhum10", soilhum10)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allSensors.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }
    
    //MARK: Leaf Wetness Sensors Available
    var activeLeafWetnessSensors: [(name: String, value: Int)] {
        let allSensors: [(String, Int?)] = [
            ("leafwetness1", leafwetness1),
            ("leafwetness2", leafwetness2),
            ("leafwetness3", leafwetness3),
            ("leafwetness4", leafwetness4),
            ("leafwetness5", leafwetness5),
            ("leafwetness6", leafwetness6),
            ("leafwetness7", leafwetness7),
            ("leafwetness8", leafwetness8)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allSensors.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }
    
    //MARK: Soil Tension Sensors Available
    var activeSoilTensionSensors: [(name: String, value: Double)] {
        let allSensors: [(String, Double?)] = [
            ("soiltens1", soiltens1),
            ("soiltens2", soiltens2),
            ("soiltens3", soiltens3),
            ("soiltens4", soiltens4)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allSensors.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }

    //MARK: Leak Sensors Available
    var activeLeakSensors: [(name: String, value: Int)] {
        let allSensors: [(String, Int?)] = [
            ("leak1", leak1),
            ("leak2", leak2),
            ("leak3", leak3),
            ("leak4", leak4)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allSensors.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }

    //MARK: Relay Sensors Available
    var activeRelays: [(name: String, value: Int)] {
        let allRelays: [(String, Int?)] = [
            ("relay1", relay1),
            ("relay2", relay2),
            ("relay3", relay3),
            ("relay4", relay4),
            ("relay5", relay5),
            ("relay6", relay6),
            ("relay7", relay7),
            ("relay8", relay8),
            ("relay9", relay9),
            ("relay10", relay10)
        ]

        // Use compactMap to filter out nil values and unwrap the Ints
        return allRelays.compactMap { (name, value) in
            // If value is not nil, return a tuple (name, unwrappedValue)
            // If value is nil, this returns nil, and compactMap filters it out
            value.map { (name: name, value: $0) }
        }
    }
    
    /// Helper function to determine if an Any value represents nil.
    private func isNil(_ any: Any) -> Bool {
        let mirror = Mirror(reflecting: any)
        // An Optional is represented as a mirror with .optional displayStyle.
        // If its children collection is empty, it means it's .none (nil).
        if mirror.displayStyle == .optional && mirror.children.isEmpty {
            return true
        }
        // Check for Objective-C's NSNull if necessary, though less common in pure Swift
        // if any is NSNull { return true }
        return false
    }
    
    /// Provides user-friendly descriptions for each data point, suitable for UI display.
       /// Access descriptions using `AmbientLastData.uiDescriptions["propertyName"]`
       public static let sensorDescriptions: [String: String] = [
           "eventRainIn": "Event Rain (in)",
           "dewPoint": "Dew Point (°F)",
           "tempF": "Outdoor Temp (°F)",
           "dateUTC": "Report Time (UTC Epoch)",
           "solarRadiation": "Solar Radiation (W/m²)",
           "lightningHour": "Lightning Strikes (Last Hour)",
           "humidity": "Outdoor Humidity (%)",
           "monthlyRainIn": "Monthly Rain (in)",
           "feelsLikeIn": "Indoor Feels Like (°F)",
           "battIn": "Indoor Sensor Battery", // Add specific interpretation if known
           "lightningDistance": "Lightning Distance (miles)",
           "tempInF": "Indoor Temp (°F)",
           "battRain": "Rain Sensor Battery", // Add interpretation if known
           "lightningTime": "Last Lightning Time (UTC Epoch)",
           "baromAbsIn": "Absolute Pressure (inHg)",
           "yearlyRainIn": "Yearly Rain (in)",
           "battLightning": "Lightning Sensor Battery", // Add interpretation if known
           "windGustMPH": "Wind Gust (MPH)",
           "feelsLike": "Outdoor Feels Like (°F)",
           "deviceId": "Device MAC Address",
           "dailyRainIn": "Daily Rain (in)",
           "windDir": "Wind Direction (°)",
           "uv": "UV Index",
           "weeklyRainIn": "Weekly Rain (in)",
           "battOut": "Outdoor Sensor Battery", // Add interpretation if known
           "date": "Report Time (Local)",
           "windDirAvg10m": "Avg Wind Direction (10 min, °)",
           "hourlyRainIn": "Hourly Rain (in)",
           "maxDailyGust": "Max Daily Gust (MPH)",
           "tz": "Timezone",
           "humidityIn": "Indoor Humidity (%)",
           "dewPointIn": "Indoor Dew Point (°F)",
           "lightningDay": "Lightning Strikes (Today)",
           "baromRelIn": "Relative Pressure (inHg)",
           "lastRain": "Last Rain Detected",
           "windSpeedMPH": "Wind Speed (MPH)",
           "soiltemp1f": "Soil Temp 1 (°F)",
           "soiltemp2f": "Soil Temp 2 (°F)",
           "soiltemp3f": "Soil Temp 3 (°F)",
           "soiltemp4f": "Soil Temp 4 (°F)",
           "soiltemp5f": "Soil Temp 5 (°F)",
           "soiltemp6f": "Soil Temp 6 (°F)",
           "soiltemp7f": "Soil Temp 7 (°F)",
           "soiltemp8f": "Soil Temp 8 (°F)",
           "soiltemp9f": "Soil Temp 9 (°F)",
           "soiltemp10f": "Soil Temp 10 (°F)",
           "soilhum1": "Soil Moisture 1 (%)",
           "soilhum2": "Soil Moisture 2 (%)",
           "soilhum3": "Soil Moisture 3 (%)",
           "soilhum4": "Soil Moisture 4 (%)",
           "soilhum5": "Soil Moisture 5 (%)",
           "soilhum6": "Soil Moisture 6 (%)",
           "soilhum7": "Soil Moisture 7 (%)",
           "soilhum8": "Soil Moisture 8 (%)",
           "soilhum9": "Soil Moisture 9 (%)",
           "soilhum10": "Soil Moisture 10 (%)",
           "leafwetness1": "Leaf Wetness 1", // Add units/scale if known
           "leafwetness2": "Leaf Wetness 2",
           "leafwetness3": "Leaf Wetness 3",
           "leafwetness4": "Leaf Wetness 4",
           "leafwetness5": "Leaf Wetness 5",
           "leafwetness6": "Leaf Wetness 6",
           "leafwetness7": "Leaf Wetness 7",
           "leafwetness8": "Leaf Wetness 8",
           "soiltens1": "Soil Tension 1 (cb/kPa)", // Specify unit based on sensor
           "soiltens2": "Soil Tension 2 (cb/kPa)",
           "soiltens3": "Soil Tension 3 (cb/kPa)",
           "soiltens4": "Soil Tension 4 (cb/kPa)",
           "gdd": "Growing Degree Days",
           "etos": "ET Solar Rad Based", // Add units
           "etrs": "ET Reference Crop Based", // Add units
           "leak1": "Leak Sensor 1 (0=Dry, 1=Wet)",
           "leak2": "Leak Sensor 2 (0=Dry, 1=Wet)",
           "leak3": "Leak Sensor 3 (0=Dry, 1=Wet)",
           "leak4": "Leak Sensor 4 (0=Dry, 1=Wet)",
           "batleak1": "Leak Sensor 1 Battery",
           "batleak2": "Leak Sensor 2 Battery",
           "batleak3": "Leak Sensor 3 Battery",
           "batleak4": "Leak Sensor 4 Battery",
           "battsm1": "Soil Sensor 1 Battery",
           "battsm2": "Soil Sensor 2 Battery",
           "battsm3": "Soil Sensor 3 Battery",
           "battsm4": "Soil Sensor 4 Battery",
           "batt_co2": "CO2 Sensor Battery",
           "batt_cellgateway": "Cell Gateway Battery",
           "co2": "CO2 Level (ppm)",
           "relay1": "Relay 1 Status (0=Off, 1=On)",
           "relay2": "Relay 2 Status",
           "relay3": "Relay 3 Status",
           "relay4": "Relay 4 Status",
           "relay5": "Relay 5 Status",
           "relay6": "Relay 6 Status",
           "relay7": "Relay 7 Status",
           "relay8": "Relay 8 Status",
           "relay9": "Relay 9 Status",
           "relay10": "Relay 10 Status",
           "pm25": "PM2.5 (µg/m³)"
       ]

       /// Helper function to get the description string for a specific property name.
       /// Returns nil if the property name string is not found as a key.
       public static func description(forPropertyName name: String) -> String? {
           return sensorDescriptions[name]
       }
}
