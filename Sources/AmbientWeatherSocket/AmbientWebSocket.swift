//
//  AmbientWebSocket.swift
//  AmbientWeatherSocket
//
//  Created by Mike Manzo on 3/8/25.
//

import Foundation
import Starscream
import Combine
import SwiftUI
import OSLog

public enum SocketStatus: String {
    case connected
    case connecting
    case disconnected
}

/// Acts as a controller for realtime access to https://ambientweather.net/account/keys
public class AmbientWebSocket: ObservableObject, WebSocketDelegate {
    private var heartbeatInterval = 30.0
    private var reconnectInterval = 2.0
    private var applicationKey: String
    private var apiKeys: [String]?
    private var socket: WebSocket?
    private var webSocketURL: URL

    @Published public var connectionStatus: SocketStatus = .disconnected
    @Published public var weatherData: AmbientWeatherData?
    @Published public var connectionError: Error?
    
    /// Provide the user with a concise visual way of showing connection status
    public var connectionIndicator: some View {
        var color: Color
        switch connectionStatus {
            case .connected:
            color = Color.green
        case .disconnected:
            color = Color.red
        case .connecting:
            color = Color.orange
        }
        return Circle()
            .fill(color)
            .frame(width: 10, height: 10)
            .padding(.trailing, 15)
    }
    
    /// Initializes the socxket and auto connects
    /// Get your keys here: https://ambientweather.net/account/keys
    /// - Parameters:
    ///   - applicationKey: Unique Application Key for your application
    ///   - apiKey: API key(s) that is linked to the weather stations you wish to connect to
    public init(applicationKey: String) {
        self.applicationKey = applicationKey
        weatherData = nil
        webSocketURL = URL(string: "https://rt2.ambientweather.net/?api=1&applicationKey=\(applicationKey)&transport=websocket")!
    }
    
    /// Connects us to https://rt2.ambientweather.net/ using socket.io
    public func connectStations(apiKeys: [String]) {
        if (apiKeys.count > 0) {
            self.apiKeys = apiKeys
            connectSocket()
        } else {
            Logger.socketStatus.warning("No API keys provided; not connecting to any stations")
        }
    }
    
    /// Helper to connect us to https://rt2.ambientweather.net/ using socket.io
    private func connectSocket() {
        var request = URLRequest(url: webSocketURL)
        request.setValue("websocket", forHTTPHeaderField: "Sec-WebSocket-Protocol")
        request.timeoutInterval = 5
        socket = WebSocket(request: request)
        socket?.delegate = self
        connectionStatus = .connecting
        socket?.connect()
        
        startHeartbeat()
    }
    
    /// Disconnect from the web socket
    public func disconnectStations() {
        connectionStatus = .disconnected
        socket?.disconnect()
    }
    
    /// if the connection is dropped; waits 2 seconds and try to reconnect us to https://rt2.ambientweather.net/
    private func reconnect() {
        DispatchQueue.main.asyncAfter(deadline: .now() + reconnectInterval) { [weak self] in
            Logger.socketStatus.info("Reconnecting WebSocket")
            self?.connectionStatus = .connecting
            self?.connectSocket()
        }
    }
        
    /// Set the reconnect interval for trying to reconnect to the socket after auto disconnect
    /// Default: 2.0 seconds
    /// - Parameter interval: interval in seconds
    public func setReconnectInterval(_ interval: Double) {
        reconnectInterval = interval
    }
    
    /// Set the heartbeat interval to try to keep teh socket alive
    /// Default: 30.0 seconds
    /// - Parameter interval: interval in seconds
    public func setHeartBeatInterval(_ interval: Double) {
        heartbeatInterval = interval
    }
    
    /// A cheat to try to keep the connection alive by pinging https://rt2.ambientweather.net/ every 30 seconds
    private func startHeartbeat() {
        Timer.scheduledTimer(withTimeInterval: heartbeatInterval, repeats: true) { [weak self] _ in
            self?.socket?.write(ping: Data())
        }
    }
    
    
    /// This is where all of teh heavy lifting ocurrs.  This is the main StarScream callback that allows us to monitor events on teh socket
    /// - Parameters:
    ///   - event: The even receieved
    ///   - client: The client it was receievd on (currently not used)
    public func didReceive(event: Starscream.WebSocketEvent, client: any Starscream.WebSocketClient) {
        switch event {
        case .connected(_):
            Logger.socketStatus.info("Wsbsocket Connected!")
            connectionStatus = .connected
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.subscribeToWeatherData()
            }
        case .disconnected(let reason, let code):
            print("Disconnected: \(reason) (Code: \(code))")
            if code == 1000 {
                Logger.socketStatus.warning("Server closed the connection intentionally. Retrying...")
                connectionStatus = .connecting
            }
            reconnect()
        case .text(let string):
            cleanupReceivedData(string)
        case .binary(let data):
            Logger.socketStatus.error("Received binary data: \(data.count) bytes")
        case .error(let error):
            Logger.socketStatus.error("WebSocket error: \(error) - Reconecting...")
            connectionStatus = .connecting
            reconnect()
        case .reconnectSuggested(let shouldReconnect):
            if shouldReconnect {
                Logger.socketStatus.info("Reconnection suggested — reconnecting...")
                connectionStatus = .connecting
                reconnect()
            }
        case .ping(_):
            Logger.socketStatus.info("Ping received; sending pong")
            socket?.write(pong: Data())
        case .pong(_):
            break
        case .cancelled:
            connectionStatus = .disconnected
            Logger.socketStatus.warning("WebSocket connection cancelled")
        case .viabilityChanged(let data):
            Logger.socketStatus.info("Connection viability changed: \(data)")
            break
        case .peerClosed:
            Logger.socketStatus.info("Peer closed the connection")
            connectionStatus = .disconnected
        }
    }
    
    /// Based on the API key(s) passed to the controller, we want to subscribe to weather updates.  This can be 1-n keys
    private func subscribeToWeatherData() {
        let subscribeMessage: [String: Any] = [
            "apiKeys" : apiKeys
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: subscribeMessage, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            socket?.write(string: "42[\"subscribe\", \(jsonString)]")       // <--- MAGIC: Socket.io-specific frame structure
        } else {
            Logger.socketStatus.error("Failed to encode subscription message.")
        }
    }
    
    /// The socket returns oddly formatted JSON dats; this cleans it up so ewe can inject it into the decoder
    /// - Parameter data: unformatted JSON data
    private func cleanupReceivedData(_ data: String) {
        if data.trimmingCharacters(in: .whitespacesAndNewlines).first != "{" &&
            data.trimmingCharacters(in: .whitespacesAndNewlines).first != "[" {
            
            guard let extractedJSON = extractDevicesJSON(from: data) else {
                return
            }

            if let jsonData = extractedJSON.data(using: .utf8) {
                do {
                    let weatherDict = try JSONDecoder().decode([AmbientWeatherData].self, from: jsonData)
                    weatherData = weatherDict[0]
                    Logger.weatherData.info("New weather data received for station:\(self.weatherData?.macAddress ?? "Unknown")")
                } catch {
                    Logger.weatherData.error("Failed to decode JSON: \(error)")
                }
            }
        }
    }
    
    /// This works in conjuction with cleanupReceivedData; we are formatting the JSON data to inject into the decoder
    /// - Parameter socketPayload: unformatted JSON Payload
    /// - Returns: properly formatted JSON to send to the decoder
    private func extractDevicesJSON(from socketPayload: String) -> String? {
        // Match the Socket.io frame structure (e.g., 42[...])
        guard let range = socketPayload.range(of: "\\[.*\\]", options: .regularExpression) else {
            return nil
        }

        // Extract the JSON string within the brackets
        let jsonString = String(socketPayload[range])
            .replacingOccurrences(of: "\n", with: "")
//            .replacingOccurrences(of: " ", with: "")              // <-- Watch this for JSON Errors

        // Try to parse and extract the 'devices' array from the JSON
        if let data = jsonString.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [Any],
           json.count > 1,
           let payload = json[1] as? [String: Any],
           let devices = payload["devices"] {

            // Serialize the extracted 'devices' object back to JSON format
            if let devicesData = try? JSONSerialization.data(withJSONObject: devices, options: .prettyPrinted),
               let devicesJSONString = String(data: devicesData, encoding: .utf8)?
                .replacingOccurrences(of: "\n", with: "") {
 //                   .replacingOccurrences(of: " ", with: "") {     // <-- Watch this for JSON Errors
                return devicesJSONString
            }
        }
        return nil
    }
}
