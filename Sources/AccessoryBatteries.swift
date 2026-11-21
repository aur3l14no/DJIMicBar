import Foundation
import IOKit

/// Owns one macOS accessory power source per linked transmitter with a valid reading.
final class AccessoryBatteries {
    private static let percentages = [100, 83, 67, 50, 33, 17, 1]

    private struct Source {
        let handle: OpaquePointer
        var details: NSDictionary?
    }
    private var sources: [Int: Source] = [:]

    func update(_ transmitters: [TXState]) {
        guard accessoryPowerAvailable() else { return }
        let known = transmitters.filter { (1...Self.percentages.count).contains($0.battery) }
        let activeUnits = Set(known.map(\.unit))
        for unit in Array(sources.keys) where !activeUnits.contains(unit) {
            if let source = sources.removeValue(forKey: unit) {
                IOPSReleasePowerSource(source.handle)
            }
        }

        for tx in known {
            let details: NSDictionary = [
                "Type": "Accessory Source",
                "Transport Type": "USB",
                "Accessory Category": "Unknown",
                "Accessory Identifier": "local.djimicbar.tx\(tx.unit)",
                "Vendor ID": USBReader.vendorID,
                "Product ID": USBReader.productID,
                "Name": "\(tx.productName ?? "DJI Mic") · TX\(tx.unit)",
                "Is Present": true,
                "Power Source State": tx.charging ? "AC Power" : "Battery Power",
                "Is Charging": tx.charging,
                "Current Capacity": Self.percentages[tx.battery - 1],
                "Max Capacity": 100
            ]
            if sources[tx.unit] == nil {
                var handle: OpaquePointer?
                guard IOPSCreatePowerSource(&handle) == kIOReturnSuccess, let handle else { continue }
                sources[tx.unit] = Source(handle: handle)
            }
            guard let source = sources[tx.unit], source.details != details else { continue }
            if IOPSSetPowerSourceDetails(source.handle, details as CFDictionary) == kIOReturnSuccess {
                sources[tx.unit]?.details = details
            }
        }
    }

    deinit {
        for source in sources.values { IOPSReleasePowerSource(source.handle) }
    }
}
