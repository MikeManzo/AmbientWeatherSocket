//
//  AmbientWeatherData.swift
//  AmbientWeatherSocket
//
//  Created by Mike Manzo on 3/9/25.
//
// https://github.com/ambient-weather/api-docs/wiki/Device-Data-Specs

import Foundation

public class AmbientWeatherData: ObservableObject, Codable {
    let lastData: AmbientLastData
    let macAddress: String
    let apiKey: String

    public let info: AmbientStationInfo
    
    public var observation: AmbientLastData {
        return lastData
    }
    
    public var stationID: String {
        return macAddress
    }
    
    /// Provide all the sensors that are reporting
    public var availableSensors: [String: Any] {
        return getAllAvailableSensors(from: lastData)
    }
    
    /// Provide all the sensors that are reporting
    /// - Parameter instance: Weather Data returned by the API
    /// - Returns: Dictonary of [sensor name: value]
    public func getAllAvailableSensors<T>(from instance: T) -> [String: Any] {
        var variablesWithValue: [String: Any] = [:]
        let mirror = Mirror(reflecting: instance)

        for child in mirror.children {
            // Ensure the property has a label (name)
            guard let name = child.label else {
                continue
            }

            let value = child.value // The actual value (can be Optional or non-Optional)
            let valueMirror = Mirror(reflecting: value)

            if valueMirror.displayStyle == .optional {
                // It's an Optional type. Check if it has a value (.some)
                // The unwrapped value is the first child of the Optional's mirror
                if let unwrappedValue = valueMirror.children.first?.value {
                     variablesWithValue[name] = unwrappedValue
                }
                // If children is empty, it's .none (nil), so we don't add it
            } else {
                // It's not an Optional type, so it must have a value.
                // Add the value directly.
                variablesWithValue[name] = value
            }
        }
        return variablesWithValue
    }
}

public struct AmbientLastData: Codable, Equatable {
    public let eventRainIn: Double?
    public let dewPoint: Double?
    public let tempF: Double?
    public let dateUTC: Int64
    public let solarRadiation: Double?
    public let lightningHour: Int?
    public let humidity: Int?
    public let monthlyRainIn: Double?
    public let feelsLikeIn: Double?
    public let battIn: Int?
    public let lightningDistance: Double?
    public let tempInF: Double?
    public let battRain: String?
    public let lightningTime: Int64?
    public let baromAbsIn: Double?
    public let yearlyRainIn: Double?
    public let battLightning: Int?
    public let windGustMPH: Double?
    public let feelsLike: Double?
    public let deviceId: String
    public let dailyRainIn: Double?
    public let windDir: Int?
    public let uv: Int?
    public let weeklyRainIn: Double?
    public let battOut: Int?
    public let date: String
    public let windDirAvg10m: Int?
    public let hourlyRainIn: Double?
    public let maxDailyGust: Double?
    public let tz: String
    public let humidityIn: Int?
    public let dewPointIn: Double?
    public let lightningDay: Int?
    public let baromRelIn: Double?
    public let lastRain: String?
    public let windSpeedMPH: Double?
    public let soiltemp1f: Double?
    public let soiltemp2f: Double?
    public let soiltemp3f: Double?
    public let soiltemp4f: Double?
    public let soiltemp5f: Double?
    public let soiltemp6f: Double?
    public let soiltemp7f: Double?
    public let soiltemp8f: Double?
    public let soiltemp9f: Double?
    public let soiltemp10f: Double?
    public let soilhum1: Int?
    public let soilhum2: Int?
    public let soilhum3: Int?
    public let soilhum4: Int?
    public let soilhum5: Int?
    public let soilhum6: Int?
    public let soilhum7: Int?
    public let soilhum8: Int?
    public let soilhum9: Int?
    public let soilhum10: Int?
    public let leafwetness1: Int?
    public let leafwetness2: Int?
    public let leafwetness3: Int?
    public let leafwetness4: Int?
    public let leafwetness5: Int?
    public let leafwetness6: Int?
    public let leafwetness7: Int?
    public let leafwetness8: Int?
    public let soiltens1: Double?
    public let soiltens2: Double?
    public let soiltens3: Double?
    public let soiltens4: Double?
    public let gdd: Int?
    public let etos: Double?
    public let etrs: Double?
    public let leak1: Int?
    public let leak2: Int?
    public let leak3: Int?
    public let leak4: Int?
    public let batleak1: Int?
    public let batleak2: Int?
    public let batleak3: Int?
    public let batleak4: Int?
    public let battsm1: Int?
    public let battsm2: Int?
    public let battsm3: Int?
    public let battsm4: Int?
    public let batt_co2: Int?
    public let batt_cellgateway: Int?
    public let co2: Int?
    public let relay1: Int?
    public let relay2: Int?
    public let relay3: Int?
    public let relay4: Int?
    public let relay5: Int?
    public let relay6: Int?
    public let relay7: Int?
    public let relay8: Int?
    public let relay9: Int?
    public let relay10: Int?
    public let pm25: Double?

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case eventRainIn = "eventrainin"
        case dewPoint = "dewPoint"
        case tempF = "tempf"
        case dateUTC = "dateutc"
        case solarRadiation = "solarradiation"
        case lightningHour = "lightning_hour"
        case humidity, monthlyRainIn = "monthlyrainin"
        case feelsLikeIn = "feelsLikein"
        case battIn = "battin"
        case lightningDistance = "lightning_distance"
        case tempInF = "tempinf"
        case battRain = "battrain"
        case lightningTime = "lightning_time"
        case baromAbsIn = "baromabsin"
        case yearlyRainIn = "yearlyrainin"
        case battLightning = "batt_lightning"
        case windGustMPH = "windgustmph"
        case feelsLike = "feelsLike"
        case deviceId
        case dailyRainIn = "dailyrainin"
        case windDir = "winddir"
        case uv, weeklyRainIn = "weeklyrainin"
        case battOut = "battout"
        case date, windDirAvg10m = "winddir_avg10m"
        case hourlyRainIn = "hourlyrainin"
        case maxDailyGust = "maxdailygust"
        case tz, humidityIn = "humidityin"
        case dewPointIn = "dewPointin"
        case lightningDay = "lightning_day"
        case baromRelIn = "baromrelin"
        case lastRain = "lastRain"
        case windSpeedMPH = "windspeedmph"
        case soiltemp1f = "soiltemp1f"
        case soiltemp2f = "soiltemp2f"
        case soiltemp3f = "soiltemp3f"
        case soiltemp4f = "soiltemp4f"
        case soiltemp5f = "soiltemp5f"
        case soiltemp6f = "soiltemp6f"
        case soiltemp7f = "soiltemp7f"
        case soiltemp8f = "soiltemp8f"
        case soiltemp9f = "soiltemp9f"
        case soiltemp10f = "soiltemp10f"
        case soilhum1 = "soilhum1"
        case soilhum2 = "soilhum2"
        case soilhum3 = "soilhum3"
        case soilhum4 = "soilhum4"
        case soilhum5 = "soilhum5"
        case soilhum6 = "soilhum6"
        case soilhum7 = "soilhum7"
        case soilhum8 = "soilhum8"
        case soilhum9 = "soilhum9"
        case soilhum10 = "soilhum10"
        case leafwetness1 = "leafwetness1"
        case leafwetness2 = "leafwetness2"
        case leafwetness3 = "leafwetness3"
        case leafwetness4 = "leafwetness4"
        case leafwetness5 = "leafwetness5"
        case leafwetness6 = "leafwetness6"
        case leafwetness7 = "leafwetness7"
        case leafwetness8 = "leafwetness8"
        case soiltens1 = "soiltens1"
        case soiltens2 = "soiltens2"
        case soiltens3 = "soiltens3"
        case soiltens4 = "soiltens4"
        case gdd = "gdd"
        case etos = "etos"
        case etrs = "etrs"
        case leak1 = "leak1"
        case leak2 = "leak2"
        case leak3 = "leak3"
        case leak4 = "leak4"
        case batleak1 = "batleak1"
        case batleak2 = "batleak2"
        case batleak3 = "batleak3"
        case batleak4 = "batleak4"
        case battsm1 = "battsm1"
        case battsm2 = "battsm2"
        case battsm3 = "battsm3"
        case battsm4 = "battsm4"
        case batt_co2 = "batt_co2"
        case batt_cellgateway = "batt_cellgateway"
        case co2 = "co2"
        case relay1 = "relay1"
        case relay2 = "relay2"
        case relay3 = "relay3"
        case relay4 = "relay4"
        case relay5 = "relay5"
        case relay6 = "relay6"
        case relay7 = "relay7"
        case relay8 = "relay8"
        case relay9 = "relay9"
        case relay10 = "relay10"
        case pm25 = "pm25"
    }
    
    // MARK: Indor Sensor
    public func hasIndoorSensor() -> Bool {
        guard battIn != nil else { return false }
        
        return true
    }
    
    // MARK: Sensor Checks
    public func hasRainSensor() -> Bool {
        guard battRain != nil else { return false }
        
        return true
    }
    
    public func hasLightningSensor() -> Bool {
        guard battLightning != nil else { return false }
        
        return true
    }
    
    // MARK: Lightning
    public var lightningDistanceKM : Double {
        return (lightningDistance ?? 0) * 1.60934
    }
    
    /// "25-Mar 7:00pm"
    public var lightningTimeLocaStacked : String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MMM'\n'h:mma"

        let date = Date(timeIntervalSince1970: TimeInterval(lightningTime ?? 0) / 1000)
    
        return dateFormatter.string(from: date)
    }

    /// "25-Mar @ 7:00pm"
    public var lightningTimeLocal : String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MMM '@' h:mma"

        let date = Date(timeIntervalSince1970: TimeInterval(lightningTime ?? 0) / 1000)
    
        return dateFormatter.string(from: date)
    }

    // MARK: Wind
    public var windSpeedKPH : Double {
        return (windSpeedMPH ?? 0) * 1.60934
    }
    public var windGustKPH: Double {
        return (windGustMPH ?? 0) * 1.60934
    }

    public var windSpeedKnots : Double {
        return (windSpeedMPH ?? 0) * 0.868976
    }
    
    public var windGustKnots: Double {
        return (windGustMPH ?? 0) * 0.868976
    }
    
    public var cardinalWindDirection: String? {
        let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                          "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let index = Int(round(Double(windDir ?? 0) / 22.5)) % 16
        return directions[index]
    }
    
    // MARK: Pressure
    public var baromAbsMb: Double {
        return (baromAbsIn ?? 0) * 33.8639
    }
    
    public var baromRelMb: Double {
        return (baromRelIn ?? 0) * 33.8639
    }

    public var baromRelkPa: Double {
        let pascalsPerInchOfMercury: Double = 3386.389
        let pascals = (baromRelIn ?? 0) * pascalsPerInchOfMercury
        let kilopascals = pascals / 1000.0
        return kilopascals
    }
    
    public var baromRelhPa: Double {
        let pascalsPerInchOfMercury: Double = 3386.389
        let pascals = (baromRelIn ?? 0) * pascalsPerInchOfMercury
        let hectopascals = pascals / 100.0
        return hectopascals
    }
    
    
    // MARK: Inside Temperature
    public var tempInC: Double {
        return ((tempInF ?? 0) - 32) * 5/9
    }
    
    public var tempInK: Double {
        return tempInC + 273.15
    }
    
    public var dewPointCIn: Double {
        return ((dewPointIn ?? 0) - 32) * 5/9
    }
    
    public var dewPointKIn: Double {
        return dewPointCIn + 273.15
    }

    public var feelsLikeCIn: Double {
        return ((feelsLikeIn ?? 0) - 32) * 5/9
    }
    
    public var feelsLikeKIn: Double {
        return feelsLikeCIn + 273.15
    }
    
    // MARK: Outside Temperature
    public var tempC: Double {
        return ((tempF ?? 0) - 32) * 5/9
    }
    
    public var tempK: Double {
        return tempC + 273.15
    }

    public var dewPointC: Double {
        return ((dewPoint ?? 0) - 32) * 5/9
    }
    
    public var dewPointK: Double {
        return dewPointC + 273.15
    }
    
    public var feelsLikeC: Double {
        return ((feelsLike ?? 0) - 32) * 5/9
    }
    
    public var feelsLikeK: Double {
        return feelsLikeC + 273.15
    }
    
    // MARK: Rain
    public var yearlyRainCm: Double {
        return (yearlyRainIn ?? 0) * 2.54
    }
    
    public var eventRainCm: Double {
        return (eventRainIn ?? 0) * 2.54
    }
    
    public var dailyRainCm: Double {
        return (dailyRainIn ?? 0) * 2.54
    }
        
    public var weeklyRainCm: Double {
        return (weeklyRainIn ?? 0) * 2.54
    }
    
    public var hourlyRainCm: Double {
        return (hourlyRainIn ?? 0) * 2.54
    }
    
    public var yearlyRainMm: Double {
        return (yearlyRainIn ?? 0) * 25.4
    }
    
    public var eventRainMm: Double {
        return (eventRainIn ?? 0) * 25.4
    }
    
    public var dailyRainMm: Double {
        return (dailyRainIn ?? 0) * 25.4
    }
        
    public var weeklyRainMm: Double {
        return (weeklyRainIn ?? 0) * 25.4
    }
    
    public var hourlyRainMm: Double {
        return (hourlyRainIn ?? 0) * 25.4
    }
    
    // MARK: Observation Data
    public var observationDate: Date {
        return Date(timeIntervalSince1970: TimeInterval(dateUTC) / 1000)
    }

    public var observationDateFormatted: String {
        return observationDate.formatted()
    }
}

public struct AmbientStationInfo: Codable {
    public let name: String
    public let coords: Coordinates
}

public struct Coordinates: Codable {
    public let address: String
    public let elevation: Double
    public let geo: Geo
    public let addressComponents: [AddressComponent]?
    public let location: String
    public let coords: CoordDetails
}

public struct Geo: Codable {
    public let type: String
    public let coordinates: [Double]
}

public struct AddressComponent: Codable {
    public let shortName: String
    public let longName: String
    public let types: [String]

    enum CodingKeys: String, CodingKey {
        case shortName = "short_name"
        case longName = "long_name"
        case types
    }
}

public struct CoordDetails: Codable {
    public let lat: Double
    public let lon: Double
}
