import SwiftUI

struct Phone: Identifiable, Equatable {
    var id: String { name }
    let name: String
    let inch: Double
    let hz: Int
    let tier: Int
}

enum PhoneDB {
    static let all: [Phone] = {
        raw.split(separator: "\n").compactMap { line in
            let p = line.split(separator: "|").map(String.init)
            guard p.count == 4, let i = Double(p[1]), let h = Int(p[2]), let t = Int(p[3]) else { return nil }
            return Phone(name: p[0], inch: i, hz: h, tier: t)
        }
    }()

    private static func norm(_ s: String) -> String {
        s.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    static func search(_ q: String) -> [Phone] {
        let tokens = q.lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)
        guard !tokens.isEmpty else { return [] }
        let nq = norm(q)
        let found = all.filter { ph in
            let n = ph.name.lowercased()
            return tokens.allSatisfy { n.contains($0) } || norm(ph.name).contains(nq)
        }
        return Array(found.sorted { $0.name.count < $1.name.count }.prefix(8))
    }

    // nombre|pulgadas|Hz|nivel (1 bajo, 2 medio, 3 alto). Datos aproximados.
    static let raw = """
Apple iPhone 7|4.7|60|1
Apple iPhone 8|4.7|60|1
Apple iPhone X|5.8|60|2
Apple iPhone XR|6.1|60|2
Apple iPhone XS|5.8|60|2
Apple iPhone XS Max|6.5|60|2
Apple iPhone SE 2020|4.7|60|2
Apple iPhone SE 2022|4.7|60|2
Apple iPhone 11|6.1|60|2
Apple iPhone 11 Pro|5.8|60|3
Apple iPhone 11 Pro Max|6.5|60|3
Apple iPhone 12 mini|5.4|60|3
Apple iPhone 12|6.1|60|3
Apple iPhone 12 Pro|6.1|60|3
Apple iPhone 12 Pro Max|6.7|60|3
Apple iPhone 13 mini|5.4|60|3
Apple iPhone 13|6.1|60|3
Apple iPhone 13 Pro|6.1|120|3
Apple iPhone 13 Pro Max|6.7|120|3
Apple iPhone 14|6.1|60|3
Apple iPhone 14 Plus|6.7|60|3
Apple iPhone 14 Pro|6.1|120|3
Apple iPhone 14 Pro Max|6.7|120|3
Apple iPhone 15|6.1|60|3
Apple iPhone 15 Plus|6.7|60|3
Apple iPhone 15 Pro|6.1|120|3
Apple iPhone 15 Pro Max|6.7|120|3
Apple iPhone 16|6.1|60|3
Apple iPhone 16 Plus|6.7|60|3
Apple iPhone 16 Pro|6.3|120|3
Apple iPhone 16 Pro Max|6.9|120|3
Apple iPhone 16e|6.1|60|3
Apple iPhone 17|6.3|120|3
Apple iPhone Air|6.5|120|3
Apple iPhone 17 Pro|6.3|120|3
Apple iPhone 17 Pro Max|6.9|120|3
Samsung Galaxy A04|6.5|60|1
Samsung Galaxy A04s|6.5|60|1
Samsung Galaxy A05|6.7|60|1
Samsung Galaxy A05s|6.7|90|1
Samsung Galaxy A06|6.7|60|1
Samsung Galaxy A12|6.5|60|1
Samsung Galaxy A13|6.6|60|1
Samsung Galaxy A14|6.6|90|1
Samsung Galaxy A15|6.5|90|2
Samsung Galaxy A16|6.7|90|2
Samsung Galaxy A23|6.6|90|2
Samsung Galaxy A24|6.5|90|2
Samsung Galaxy A25|6.5|120|2
Samsung Galaxy A26|6.7|120|2
Samsung Galaxy A32|6.4|90|2
Samsung Galaxy A33|6.4|90|2
Samsung Galaxy A34|6.6|120|2
Samsung Galaxy A35|6.6|120|2
Samsung Galaxy A36|6.7|120|2
Samsung Galaxy A52|6.5|90|2
Samsung Galaxy A53|6.5|120|2
Samsung Galaxy A54|6.4|120|2
Samsung Galaxy A55|6.6|120|2
Samsung Galaxy A56|6.7|120|2
Samsung Galaxy S20|6.2|120|3
Samsung Galaxy S21|6.2|120|3
Samsung Galaxy S21 Ultra|6.8|120|3
Samsung Galaxy S22|6.1|120|3
Samsung Galaxy S22 Ultra|6.8|120|3
Samsung Galaxy S23|6.1|120|3
Samsung Galaxy S23 Ultra|6.8|120|3
Samsung Galaxy S24|6.2|120|3
Samsung Galaxy S24 Ultra|6.8|120|3
Samsung Galaxy S25|6.2|120|3
Samsung Galaxy S25 Ultra|6.9|120|3
Xiaomi Redmi A3|6.7|90|1
Xiaomi Redmi 9A|6.5|60|1
Xiaomi Redmi 9C|6.5|60|1
Xiaomi Redmi 10|6.5|90|1
Xiaomi Redmi 12|6.8|90|1
Xiaomi Redmi 12C|6.7|60|1
Xiaomi Redmi 13|6.8|90|1
Xiaomi Redmi 13C|6.7|90|1
Xiaomi Redmi Note 10|6.4|60|2
Xiaomi Redmi Note 10 Pro|6.7|120|2
Xiaomi Redmi Note 11|6.4|90|2
Xiaomi Redmi Note 11 Pro|6.7|120|2
Xiaomi Redmi Note 12|6.7|120|2
Xiaomi Redmi Note 12 Pro|6.7|120|2
Xiaomi Redmi Note 13|6.7|120|2
Xiaomi Redmi Note 13 Pro|6.7|120|2
Xiaomi Redmi Note 13 Pro Plus|6.7|120|3
Xiaomi Redmi Note 14|6.7|120|2
Xiaomi Redmi Note 14 Pro|6.7|120|2
Xiaomi POCO C65|6.7|90|1
Xiaomi POCO M6 Pro|6.8|90|2
Xiaomi POCO X3 Pro|6.7|120|2
Xiaomi POCO X5 Pro|6.7|120|2
Xiaomi POCO X6|6.7|120|2
Xiaomi POCO X6 Pro|6.7|120|3
Xiaomi POCO F3|6.7|120|3
Xiaomi POCO F5|6.7|120|3
Xiaomi POCO F6|6.7|120|3
Xiaomi 13|6.4|120|3
Xiaomi 13T|6.7|144|3
Xiaomi 14|6.4|120|3
Xiaomi 14T|6.7|144|3
Motorola moto e13|6.5|60|1
Motorola moto g13|6.5|60|1
Motorola moto g14|6.5|60|1
Motorola moto g23|6.5|90|1
Motorola moto g24|6.6|90|1
Motorola moto g34|6.5|120|2
Motorola moto g54|6.5|120|2
Motorola moto g73|6.5|120|2
Motorola moto g84|6.5|120|2
Motorola Edge 40|6.6|144|3
Motorola Edge 30 Fusion|6.6|144|3
Realme C21Y|6.5|60|1
Realme C35|6.6|60|1
Realme C53|6.7|90|1
Realme C55|6.7|90|1
Realme C67|6.7|90|1
Realme 8|6.4|60|2
Realme 9|6.4|90|2
Realme 10|6.4|90|2
Realme 11|6.7|120|2
Realme 11 Pro|6.7|120|2
Realme 12 Pro|6.7|120|2
Realme GT Neo 3|6.7|120|3
Infinix Smart 7|6.6|60|1
Infinix Smart 8|6.6|90|1
Infinix Hot 10|6.8|90|1
Infinix Hot 12|6.8|90|1
Infinix Hot 20|6.8|90|1
Infinix Hot 30|6.8|90|1
Infinix Hot 40 Pro|6.8|120|1
Infinix Note 30|6.8|120|2
Infinix Zero 30|6.8|144|2
Tecno Spark 8|6.6|90|1
Tecno Spark 10|6.6|90|1
Tecno Spark 20|6.6|90|1
Tecno Camon 20|6.7|120|2
Tecno Pova 5|6.8|120|2
Oppo A15|6.5|60|1
Oppo A17|6.6|60|1
Oppo A58|6.7|90|1
Oppo A78|6.4|90|2
Oppo Reno 8|6.4|90|2
Oppo Reno 10|6.7|120|2
Oppo Find X5 Pro|6.7|120|3
Vivo Y20|6.5|60|1
Vivo Y21|6.5|60|1
Vivo Y36|6.6|90|1
Vivo V27|6.8|120|2
Vivo V29|6.8|120|2
Vivo X80 Pro|6.8|120|3
Vivo iQOO Neo 7|6.8|120|3
Google Pixel 6a|6.1|60|3
Google Pixel 7|6.3|90|3
Google Pixel 7a|6.1|90|3
Google Pixel 8|6.2|120|3
Google Pixel 8a|6.1|120|3
Google Pixel 8 Pro|6.7|120|3
Google Pixel 9|6.3|120|3
Google Pixel 9 Pro|6.3|120|3
Google Pixel 9 Pro XL|6.8|120|3
OnePlus 9|6.6|120|3
OnePlus 10 Pro|6.7|120|3
OnePlus 11|6.7|120|3
OnePlus 12|6.8|120|3
OnePlus Nord CE 3 Lite|6.7|120|2
Asus ROG Phone 6|6.8|144|3
Asus ROG Phone 7|6.8|144|3
Nubia Red Magic 8 Pro|6.8|120|3
"""
}

struct SavedPhone: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var inch: Double
    var hz: Int
    var tier: Int
}

struct SensiResult {
    var rows: [(String, Int, Int)]   // nombre, valor escalado, porcentaje
    var btn: Int
    var fingers: String
    var gfx: String
    var fps: String
}

final class SensiVM: ObservableObject {
    @Published var query = ""
    @Published var name = ""
    @Published var inch = 6.5
    @Published var hz = 60
    @Published var tier = 2
    @Published var game = "Free Fire"
    @Published var scale = 100
    @Published var style = "Equilibrado"
    @Published var saved: [SavedPhone] = [] { didSet { persist() } }

    private let key = "sgsensi.saved.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: "sgsensi.saved.v1"),
           let list = try? JSONDecoder().decode([SavedPhone].self, from: data) {
            saved = list
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var suggestions: [Phone] {
        query == name ? [] : PhoneDB.search(query)
    }

    func pick(_ p: Phone) {
        name = p.name
        query = p.name
        inch = p.inch
        hz = [60, 90, 120, 144].min(by: { abs($0 - p.hz) < abs($1 - p.hz) }) ?? 60
        tier = p.tier
    }

    func load(_ s: SavedPhone) {
        name = s.name
        query = s.name
        inch = s.inch
        hz = s.hz
        tier = s.tier
    }

    func saveCurrent() {
        let n = name.isEmpty ? (query.isEmpty ? "Mi teléfono" : query) : name
        saved.removeAll { $0.name == n }
        saved.insert(SavedPhone(name: n, inch: inch, hz: hz, tier: tier), at: 0)
        if saved.count > 8 { saved = Array(saved.prefix(8)) }
    }

    func compute() -> SensiResult {
        let mult: Double = style == "Preciso" ? 0.9 : (style == "Rápido" ? 1.12 : 1.0)
        var g = 50.0 + (inch - 6.5) * 8.0
        g += hz >= 120 ? 4 : (hz >= 90 ? 2 : 0)
        g += tier == 1 ? -4 : (tier == 3 ? 2 : 0)
        g = min(95, max(15, g * mult))

        let base: [(String, Double)] = [
            ("General", g), ("Mira roja", g * 0.95), ("Mira 2x", g * 0.85),
            ("Mira 4x", g * 0.75), ("Francotirador", g * 0.55), ("Giroscopio", g * 0.6)
        ]
        let sc = Double(scale) / 100.0
        let rows = base.map { ($0.0, Int(($0.1 * sc).rounded()), Int($0.1.rounded())) }

        let btn = min(85, max(40, Int((60.0 + (6.5 - inch) * 6.0).rounded())))
        let fingers = inch < 6.2 ? "2 a 3" : (inch <= 6.9 ? "3" : (inch <= 8 ? "3 a 4" : "4 a 5"))
        let gfx = tier == 1 ? "Suave" : (tier == 2 ? "Medio" : (hz >= 90 ? "Alto o Ultra" : "Alto"))
        let fps: String
        if tier == 1 { fps = "30 a 60" }
        else if tier == 2 { fps = hz >= 90 ? "60 a 90" : "60" }
        else { fps = hz >= 120 ? "90 a 120" : (hz >= 90 ? "90" : "60") }
        return SensiResult(rows: rows, btn: btn, fingers: fingers, gfx: gfx, fps: fps)
    }

    func summary() -> String {
        let r = compute()
        let phone = name.isEmpty ? "Mi teléfono" : name
        var t = "\(game.isEmpty ? "Juego" : game) · \(phone) (\(inch) in, \(hz) Hz)\n"
        t += "Estilo: \(style) · Slider máx. \(scale)\n"
        for row in r.rows { t += "\(row.0): \(row.1)\n" }
        t += "Botón de disparo: \(r.btn) · Dedos: \(r.fingers) · Gráficos: \(r.gfx) · FPS: \(r.fps)\n— Made by SG"
        return t
    }
}
