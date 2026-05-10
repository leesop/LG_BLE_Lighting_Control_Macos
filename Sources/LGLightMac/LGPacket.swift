import Foundation

/// LG 구형 스마트전구 BLE 패킷 (`lg_light_cli.py` / UWP `lglight` 규격).
enum LGPacket {
    private static let cmdDimming: UInt8 = 0x01

    static func brightnessPacket(percent: Int) -> Data {
        let value = max(0, min(100, percent))
        var packet = [UInt8](repeating: 0, count: 19)
        packet[0] = 0x02
        packet[1] = cmdDimming
        packet[2] = 0x08
        let payload: [UInt8] = [0x00, 0x00, UInt8(value), 0x00, 0x00, 0x00, 0x01, 0x00]
        for i in 0 ..< 8 {
            packet[3 + i] = payload[i]
        }
        packet[18] = 0x03
        return Data(packet)
    }
}
