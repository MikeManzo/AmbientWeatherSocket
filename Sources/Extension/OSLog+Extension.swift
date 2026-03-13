//
//  OSLog+Extension.swift
//  AmbientWeatherSocket
//
//  Created by Mike Manzo on 3/10/25.
//

import OSLog

extension Logger {
    /// Using our bundle identifier is a great way to ensure a unique identifier.
    private static var subsystem = Bundle.main.bundleIdentifier!

    /// Logs the status of the socket
    static let socketStatus = Logger(subsystem: subsystem, category: "socketStatus")

    /// All logs related to the station and its observations.
    static let weatherData = Logger(subsystem: subsystem, category: "weatherData")
}
