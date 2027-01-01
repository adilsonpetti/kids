import SwiftUI

struct ContentView: View {
    @StateObject private var store = KidsRulesStore()
    @State private var codeInput = ""
    @State private var consentAccepted = false
    @State private var statusMessage = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !store.isPaired {
                        pairingSection
                    } else {
                        activeSection
                    }
                    if !statusMessage.isEmpty {
                        Text(statusMessage)
                            .font(.footnote)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.teal.opacity(0.12))
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationTitle("Protege Kids")
        }
        .onOpenURL { url in
            if url.scheme == "protegekids",
               let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let code = comps.queryItems?.first(where: { $0.name == "code" })?.value {
                codeInput = code.uppercased()
            }
        }
    }

    private var pairingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("1. Vincular iPhone com consentimento")
                .font(.headline)
            Text("Digite o código de vinculação gerado no painel dos pais. Nenhum dado oculto é coletado.")
                .font(.caption)
                .foregroundColor(.secondary)

            TextField("Código (ex.: A1B2C3)", text: $codeInput)
                .textInputAutocapitalization(.characters)
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)

            Toggle("Autorizo o gerenciamento parental deste aparelho", isOn: $consentAccepted)
                .font(.caption)

            Button("Vincular iPhone") {
                pairDevice()
            }
            .buttonStyle(.borderedProminent)
            .tint(.teal)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(radius: 2)
    }

    private var activeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Controles Ativos")
                .font(.headline)
            VStack(alignment: .leading, spacing: 4) {
                Text("Modo: \(store.mode.uppercased())")
                Text("Limite diário: \(store.dailyLimitMin) min")
                Text("Descanso: \(store.bedtimeStart) às \(store.bedtimeEnd)")
                Text("Pesquisa Segura: \(store.safeSearch ? "Ativa" : "Inativa")")
            }
            .font(.subheadline)

            Button("Sincronizar Regras Agora") {
                syncNow()
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)

            Button("Botão de Ajuda / Emergência (SOS)") {
                sendSos()
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(radius: 2)
    }

    private func pairDevice() {
        let code = codeInput.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard code.count >= 4 else {
            statusMessage = "Digite o código de vinculação."
            return
        }
        guard consentAccepted else {
            statusMessage = "Aceite o termo de consentimento."
            return
        }
        var body = KidsApiClient.deviceInfoPayload()
        body["code"] = code
        body["consent_accepted"] = true
        KidsApiClient.request(method: "POST", route: "pair/confirm", body: body) { resp in
            DispatchQueue.main.async {
                if resp["ok"] as? Bool == true {
                    store.savePairing(
                        deviceId: resp["device_id"] as? String ?? "",
                        childId: resp["child_id"] as? String ?? "",
                        token: resp["device_token"] as? String ?? ""
                    )
                    statusMessage = "iPhone vinculado com sucesso!"
                    syncNow()
                } else {
                    statusMessage = "Falha ao vincular: \(resp["error"] as? String ?? "erro")"
                }
            }
        }
    }

    private func syncNow() {
        let tok = store.deviceToken
        guard !tok.isEmpty else { return }
        KidsApiClient.request(method: "POST", route: "device/heartbeat", body: KidsApiClient.deviceInfoPayload(), token: tok) { _ in }
        KidsApiClient.request(method: "GET", route: "device/rules", token: tok) { resp in
            DispatchQueue.main.async {
                if resp["ok"] as? Bool == true, let rules = resp["rules"] as? [String: Any] {
                    store.saveRules(rules)
                    statusMessage = "Regras sincronizadas!"
                } else {
                    statusMessage = "Erro ao sincronizar regras."
                }
            }
        }
    }

    private func sendSos() {
        let tok = store.deviceToken
        guard !tok.isEmpty else { return }
        KidsApiClient.request(
            method: "POST",
            route: "device/sos",
            body: ["message": "A criança acionou o botão de ajuda no iPhone!"],
            token: tok
        ) { resp in
            DispatchQueue.main.async {
                statusMessage = (resp["ok"] as? Bool == true)
                    ? "Alerta SOS enviado aos pais!"
                    : "Erro ao enviar SOS."
            }
        }
    }
}

