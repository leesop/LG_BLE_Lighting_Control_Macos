import Combine
import CoreBluetooth
import Foundation

/// LG 전구 BLE 제어. 마지막으로 사용한 전원·밝기는 `UserDefaults`에 두고 앱 재실행 시 복구합니다.
final class LightBluetoothManager: NSObject, ObservableObject {
    @Published private(set) var statusText: String = L10n.statusLine(L10n.BLEStatus.initializing)
    @Published var brightnessPercent: Double = 100
    @Published var isPowerOn: Bool = true

    private static let serviceUUID = CBUUID(string: "00001851-0000-1000-8000-00805f9b34fb")
    private static let writeCharUUID = CBUUID(string: "0000b1e7-0000-1000-8000-00805f9b34fb")
    private static let savedPeripheralKey = "LGLightSavedPeripheralUUID"
    private static let persistedBrightnessKey = "LGLightLastBrightnessPercent"
    private static let persistedPowerOnKey = "LGLightLastPowerOn"

    private static let nameHints: [String] = [
        "lighting", "smartlight", "smart light", "lglighting", "lg lighting", "lg smart",
    ]

    private var cancellables = Set<AnyCancellable>()
    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?

    override init() {
        super.init()
        loadPersistedUIState()
        $brightnessPercent
            .combineLatest($isPowerOn)
            .dropFirst()
            .sink { [weak self] brightness, powerOn in
                self?.persistUIState(brightness: brightness, powerOn: powerOn)
            }
            .store(in: &cancellables)
        central = CBCentralManager(delegate: self, queue: .main)
    }

    /// 앱 종료 시 등에서 즉시 디스크에 반영할 때 호출합니다.
    func persistUIStateForQuit() {
        persistUIState(brightness: brightnessPercent, powerOn: isPowerOn)
    }

    func applyBrightness() {
        guard let ch = writeCharacteristic, let p = peripheral else {
            setStatus(L10n.BLEStatus.noWriteCharacteristic)
            return
        }
        let effectivePercent = isPowerOn ? Int(brightnessPercent.rounded()) : 0
        let packet = LGPacket.brightnessPacket(percent: effectivePercent)
        if ch.properties.contains(.write) {
            p.writeValue(packet, for: ch, type: .withResponse)
        } else if ch.properties.contains(.writeWithoutResponse) {
            p.writeValue(packet, for: ch, type: .withoutResponse)
        } else {
            setStatus(L10n.BLEStatus.characteristicNotWritable)
        }
    }

    private func persistUIState(brightness: Double, powerOn: Bool) {
        let defaults = UserDefaults.standard
        defaults.set(brightness, forKey: Self.persistedBrightnessKey)
        defaults.set(powerOn, forKey: Self.persistedPowerOnKey)
    }

    private func loadPersistedUIState() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.persistedBrightnessKey) != nil {
            brightnessPercent = min(100, max(0, defaults.double(forKey: Self.persistedBrightnessKey)))
        }
        if defaults.object(forKey: Self.persistedPowerOnKey) != nil {
            isPowerOn = defaults.bool(forKey: Self.persistedPowerOnKey)
        }
    }

    private func setStatus(_ line: String) {
        statusText = L10n.statusLine(line)
    }

    private func savedUUID() -> UUID? {
        guard let s = UserDefaults.standard.string(forKey: Self.savedPeripheralKey) else { return nil }
        return UUID(uuidString: s)
    }

    private func saveUUID(_ id: UUID) {
        UserDefaults.standard.set(id.uuidString, forKey: Self.savedPeripheralKey)
    }

    private func nameLooksLikeLG(_ name: String) -> Bool {
        let n = name.lowercased().replacingOccurrences(of: ":", with: "").replacingOccurrences(of: "-", with: " ")
        return Self.nameHints.contains { n.contains($0) }
    }

    private func shouldConnect(name: String?, advServices: [CBUUID]?, peripheralId: UUID) -> Bool {
        if let u = savedUUID(), u == peripheralId { return true }
        if let services = advServices, services.contains(Self.serviceUUID) { return true }
        if let name, nameLooksLikeLG(name) { return true }
        if let name, name.trimmingCharacters(in: .whitespacesAndNewlines) == "LG Lighting" { return true }
        return false
    }

    private func startScanIfPoweredOn() {
        guard central.state == .poweredOn else { return }
        writeCharacteristic = nil
        peripheral = nil
        setStatus(L10n.BLEStatus.scanning)
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    private func connect(_ p: CBPeripheral) {
        central.stopScan()
        peripheral = p
        p.delegate = self
        saveUUID(p.identifier)
        setStatus(L10n.BLEStatus.connecting)
        central.connect(p, options: nil)
    }
}

extension LightBluetoothManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            startScanIfPoweredOn()
        case .unauthorized:
            setStatus(L10n.BLEStatus.bluetoothUnauthorized)
        case .poweredOff:
            setStatus(L10n.BLEStatus.bluetoothOff)
        case .resetting:
            setStatus(L10n.BLEStatus.bluetoothResetting)
        default:
            setStatus(L10n.BLEStatus.bluetoothUnavailable)
        }
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let advName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let nm = advName ?? peripheral.name
        let svc = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID]
        guard shouldConnect(name: nm, advServices: svc, peripheralId: peripheral.identifier) else { return }
        if self.peripheral == nil {
            connect(peripheral)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        setStatus(L10n.BLEStatus.connectedDiscovering)
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        setStatus(L10n.BLEStatus.connectionFailed(error?.localizedDescription ?? L10n.BLEStatus.unknownError))
        startScanIfPoweredOn()
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        writeCharacteristic = nil
        self.peripheral = nil
        setStatus(L10n.BLEStatus.disconnectedRescanning)
        startScanIfPoweredOn()
    }
}

extension LightBluetoothManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error {
            setStatus(L10n.BLEStatus.serviceError(error.localizedDescription))
            return
        }
        guard let svc = peripheral.services?.first(where: { $0.uuid == Self.serviceUUID }) else {
            setStatus(L10n.BLEStatus.service1851Missing)
            return
        }
        peripheral.discoverCharacteristics([Self.writeCharUUID], for: svc)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let error {
            setStatus(L10n.BLEStatus.characteristicError(error.localizedDescription))
            return
        }
        guard let ch = service.characteristics?.first(where: { $0.uuid == Self.writeCharUUID }) else {
            setStatus(L10n.BLEStatus.writeCharacteristicMissing)
            return
        }
        writeCharacteristic = ch
        setStatus(L10n.BLEStatus.readyBrightness)
        applyBrightness()
    }

    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error {
            setStatus(L10n.BLEStatus.writeFailed(error.localizedDescription))
        }
    }
}
