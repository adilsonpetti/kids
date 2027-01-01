# Protege Kids — iOS (Swift / SwiftUI)

Projeto iOS conectado à API `https://asix.asixtelecom.com.br/oren/kids_api.php`.

## Como compilar no Mac (Xcode)
1. Copie a pasta `ios_kids/` para um Mac com **Xcode 15+**.
2. Crie um novo projeto **App (SwiftUI)** no Xcode (`Bundle Identifier: br.com.protegekids.ios`, `iOS 16.0+`).
3. Substitua/adicione os arquivos `ProtegeKidsApp.swift`, `KidsRulesStore.swift`, `KidsApiClient.swift`, `ContentView.swift` e `Info.plist`.
4. (Opcional para bloqueio de apps no iPhone) Adicione a capability **Family Controls** (`com.apple.developer.family-controls`) na aba *Signing & Capabilities* com uma conta Apple Developer aprovada.
5. Conecte o iPhone e clique em **Run (⌘R)**.
