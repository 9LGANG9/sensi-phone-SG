import SwiftUI
import UIKit

struct SensiView: View {
    @StateObject private var vm = SensiVM()
    @State private var inchText = ""
    @State private var scaleText = ""
    @State private var copied = false

    var body: some View {
        ZStack {
            Chrome.panel.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    header
                    searchCard
                    specsCard
                    gameCard
                    resultCard
                    if !vm.saved.isEmpty { savedCard }
                    Text("Made by SG")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .italic()
                        .tracking(3)
                        .foregroundStyle(Chrome.text)
                        .shadow(color: Color.black.opacity(0.7), radius: 2, y: 2)
                        .padding(.vertical, 8)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            inchText = String(format: "%.1f", vm.inch)
            scaleText = String(vm.scale)
        }
    }

    private var header: some View {
        VStack(spacing: 2) {
            Text("SENSI PHONE")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .tracking(5)
                .foregroundStyle(Chrome.text)
                .shadow(color: Color.black.opacity(0.6), radius: 3, y: 2)
            Text("SENSIBILIDAD PARA CUALQUIER TELÉFONO")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundStyle(Color.iceBlue.opacity(0.85))
        }
        .padding(.top, 10)
    }

    private func field(_ placeholder: String, _ text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.iceBlue)
            .autocorrectionDisabled()
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(Chrome.dark))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.iceBlue.opacity(0.35), lineWidth: 1))
    }

    private var searchCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "TU TELÉFONO")
            field("Ej: iPhone 13, Galaxy A54, Redmi Note 12", $vm.query)
                .textInputAutocapitalization(.never)
            ForEach(vm.suggestions) { p in
                Button {
                    vm.pick(p)
                    inchText = String(format: "%.1f", p.inch)
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                } label: {
                    HStack {
                        Text(p.name)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                        Spacer()
                        Text("\(String(format: "%.1f", p.inch)) in · \(p.hz) Hz")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.skyMetal)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Chrome.dark))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.iceBlue.opacity(0.3), lineWidth: 1))
                }
            }
            if vm.suggestions.isEmpty && !vm.query.isEmpty && vm.query != vm.name {
                Text("No lo tengo en mi lista. Llena las especificaciones a mano aquí abajo.")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Color.iceBlue.opacity(0.85))
            }
        }
        .panelCard()
    }

    private var specsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "ESPECIFICACIONES (EDITABLES)")
            MiniLabel(text: "PANTALLA (PULGADAS)")
            field("6.5", $inchText)
                .keyboardType(.decimalPad)
                .onChange(of: inchText) { t in
                    if let d = Double(t.replacingOccurrences(of: ",", with: ".")), d >= 4, d <= 13 {
                        vm.inch = d
                    }
                }
            MiniLabel(text: "NIVEL DEL TELÉFONO")
            SegPicker(options: [("Bajo", 1), ("Medio", 2), ("Alto", 3)], selection: $vm.tier)
            MiniLabel(text: "FRECUENCIA DE PANTALLA (Hz)")
            SegPicker(options: [("60", 60), ("90", 90), ("120", 120), ("144", 144)], selection: $vm.hz)
            Text("Los datos de la lista son aproximados. Si algo no coincide con tu teléfono, corrígelo aquí.")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.iceBlue.opacity(0.8))
        }
        .panelCard()
    }

    private var gameCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "TU JUEGO Y ESTILO")
            MiniLabel(text: "JUEGO")
            field("Free Fire", $vm.game)
            MiniLabel(text: "MÁXIMO DEL SLIDER DEL JUEGO")
            field("100", $scaleText)
                .keyboardType(.numberPad)
                .onChange(of: scaleText) { t in
                    if let v = Int(t), v >= 10, v <= 1000 { vm.scale = v }
                }
            MiniLabel(text: "ESTILO")
            SegPicker(options: [("Preciso", "Preciso"), ("Equilibrado", "Equilibrado"), ("Rápido", "Rápido")],
                      selection: $vm.style)
        }
        .panelCard()
    }

    private var resultCard: some View {
        let r = vm.compute()
        return VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "SENSIBILIDAD RECOMENDADA")
            ForEach(Array(r.rows.enumerated()), id: \.offset) { _, row in
                VStack(spacing: 5) {
                    HStack {
                        Text(row.0)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                        Spacer()
                        Text("\(row.1)")
                            .font(.system(size: 24, weight: .black, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                    }
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.navy)
                        GeometryReader { geo in
                            Capsule()
                                .fill(Chrome.bar)
                                .frame(width: geo.size.width * CGFloat(row.2) / 100)
                        }
                    }
                    .frame(height: 10)
                    .overlay(Capsule().stroke(Color.iceBlue.opacity(0.3), lineWidth: 1))
                }
            }
            extraRow("Botón de disparo (tamaño)", "\(r.btn)")
            extraRow("Dedos recomendados", r.fingers)
            extraRow("Gráficos", r.gfx)
            extraRow("FPS", r.fps)

            HStack(spacing: 10) {
                Button(copied ? "¡COPIADO!" : "COPIAR") {
                    UIPasteboard.general.string = vm.summary()
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
                }
                .buttonStyle(MetalButtonStyle())
                ShareLink(item: vm.summary()) { Text("COMPARTIR") }
                    .buttonStyle(MetalButtonStyle())
            }
            Button("GUARDAR TELÉFONO") { vm.saveCurrent() }
                .buttonStyle(MetalButtonStyle())

            Text("Es un punto de partida calculado con el tamaño, la frecuencia y el nivel del teléfono. No es una configuración oficial del juego: ajusta a tu gusto.")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.iceBlue.opacity(0.8))
        }
        .panelCard()
    }

    private func extraRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Color.iceBlue)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.iceBlue)
        }
        .padding(.top, 8)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.iceBlue.opacity(0.2)).frame(height: 1)
        }
    }

    private var savedCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(text: "TELÉFONOS GUARDADOS")
            ForEach(vm.saved) { s in
                HStack(spacing: 8) {
                    Button {
                        vm.load(s)
                        inchText = String(format: "%.1f", s.inch)
                    } label: {
                        Text("\(s.name) · \(String(format: "%.1f", s.inch)) in · \(s.hz) Hz")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Chrome.dark))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.iceBlue.opacity(0.3), lineWidth: 1))
                    }
                    Button {
                        vm.saved.removeAll { $0.id == s.id }
                    } label: {
                        Text("✕")
                            .font(.system(size: 14, weight: .black, design: .rounded))
                            .foregroundStyle(Color.iceBlue)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Chrome.button))
                    }
                }
            }
        }
        .panelCard()
    }
}

#Preview { SensiView() }
