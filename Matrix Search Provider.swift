import SwiftUI
import WebKit

// --- 1. MODELS ---
struct MatrixNode: Identifiable {
    let id = UUID()
    let title: String
    let content: String
}

struct MatrixLink: Identifiable, Codable {
    let id: UUID
    let title: String
    let url: String
    let description: String
    let creator: String
}

// --- 2. ENGINE (MANUALE COME LINK + ERRORI IN ALTO) ---
class MatrixSearchProvider: ObservableObject {
    @Published var currentHTML: String = ""
    @Published var isScanning: Bool = false
    
    private let externalLinks: [MatrixLink] = [
        MatrixLink(id: UUID(), title: "ALIEXPRESS", url: "https://www.aliexpress.com", description: "Risparmia oltre 2 dollari sul tuo primo ordine con un coupon esclusivo.", creator: ""),
        MatrixLink(id: UUID(), title: "AMAZON", url: "https://www.amazon.com", description: "Scopri Migliaia di Prodotti. Leggi le Recensioni dei Clienti e Trova i Più Venduti. Ottieni Offerte su articoli simili su Amazon.", creator: ""),
        MatrixLink(id: UUID(), title: "CANVA", url: "https://www.canva.com", description: "Canva è uno strumento gratuito di progettazione grafica online. Usalo per creare post per social, presentazioni, poster, video, loghi e tanto altro.", creator: ""),
        MatrixLink(id: UUID(), title: "CHAT GPT", url: "https://chatgpt.com", description: "Scopri un Mondo di Possibilità con ChatGPT. Facile da Usare, Disponibile Sempre e Ovunque.", creator: ""),
        MatrixLink(id: UUID(), title: "CRAZY GAMES", url: "https://www.crazygames.com", description: "CrazyGames include gli ultimi e i migliori giochi online gratis. Puoi accedere a giochi divertenti senza interruzioni da download, annunci o pop-up invadenti.", creator: ""),
        MatrixLink(id: UUID(), title: "DISCORD", url: "https://www.discord.com", description: "Discord è ottimo per giocare e rilassarsi con gli amici, o anche per costruire una comunità mondiale. Personalizza il tuo spazio per parlare, giocare e uscire", creator: ""),
        MatrixLink(id: UUID(), title: "DUCK DUCK GO", url: "https://www.duckduckgo.com", description: "La società per la privacy di Internet che ti consente di prendere il controllo senza soluzione di continuità delle tue informazioni personali online, senza compromessi.", creator: ""),
        MatrixLink(id: UUID(), title: "EBAY", url: "https://www.ebay.com", description: "Offerte imperdibili su nuovo, usato e ricondizionato da negozi e venditori privati. Compra e vendi elettronica, videogiochi e collezionismo.", creator: ""),
        MatrixLink(id: UUID(), title: "FACEBOOK", url: "https://www.facebook.com", description: "Crea un account o accedi a Facebook. Connettiti con amici, familiari e altre persone che conosci. Condividi foto e video, invia messaggi e ricevi proposte e trend.", creator: ""),
        MatrixLink(id: UUID(), title: "GITHUB", url: "https://www.github.com", description: "GitHub è un servizio di hosting per progetti software, di proprietà della società GitHub Inc., con sede legale a San Francisco in California, controllata da Microsoft.", creator: ""),
        MatrixLink(id: UUID(), title: "GOOGLE MAPS", url: "https://www.maps.com", description: "Google Maps è un servizio internet geografico sviluppato da Google che consente la ricerca e la visualizzazione di carte geografiche di buona parte della Terra. Accessibile da sito web, o da app mobile, impiega mappe ottenute con una variante della proiezione di Mercatore.", creator: ""),
        MatrixLink(id: UUID(), title: "GOOGLE SEARCH", url: "https://www.google.com", description: "Google Search è un motore di ricerca per internet. Oltre a categorie e indicizzare le risorse del World Wide Web.", creator: ""),
        MatrixLink(id: UUID(), title: "INSTAGRAM", url: "https://www.instagram.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "LINKEDIN", url: "https://www.linkedin.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "MICROSOFT LIVE", url: "https://www.live.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "MICROSOFT BING", url: "https://www.bing.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "MICROSOFT OFFICE", url: "https://www.office.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "MINECRAFT WEB", url: "https://www.minecraft.net", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "NETFLIX", url: "https://www.netflix.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "PINTEREST", url: "https://www.pinterest.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "POKI", url: "https://www.poki.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "REDDIT", url: "https://www.reddit.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "ROBLOX", url: "https://www.roblox.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "SPOTIFY", url: "https://www.spotify.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "SUBITO", url: "https://www.subito.it", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "TEMU", url: "https://www.temu.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "TIKTOK", url: "https://www.tiktok.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "TRECCANI", url: "https://www.treccani.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "TWICH", url: "https://www.twich.tv", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "TWITTER", url: "https://www.x.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "WHATSAPP", url: "https://www.whatsapp.com", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "WIKIPEDIA", url: "https://www.wikipedia.org", description: "", creator: ""),
        MatrixLink(id: UUID(), title: "YOUTUBE", url: "https://www.youtube.com", description: "", creator: "")
    ]
    
    init() {
        self.currentHTML = generateHTML(title: "SYSTEM READY", body: "In attesa di input...")
    }
    
    func startMatrixScan(query: String) {
        isScanning = true
        let q = query.lowercased()
        
        let filteredLinks = externalLinks.filter {
            $0.title.lowercased().contains(q) || $0.creator.lowercased().contains(q)
        }
        
        var resultBody = ""
        var errorHeader = ""
        
        // 1. GESTIONE ERRORI IN ALTO
        if filteredLinks.isEmpty && !q.isEmpty {
            if !["system", "core system", "system ready", "istruction", "istruzioni", "systema", "nucleo di sistema", "sistema operativo", "core", "nodo", "node"].contains(q) {
                errorHeader = "<p style='color: #00FF41; margin-bottom: 20px;'>Nessun nodo trovato per '\(query.uppercased())'</p>"
            } else if ["system", "core_system"].contains(q) {
                errorHeader = "<p style='color: #00FF41; margin-bottom: 20px;'>Nessun link trovato per '\(query.uppercased())'</p>"
            }
        }
        
        // 2. NODO SYSTEM (COME LINK CLICCABILE)
        if q.contains("system") || q.contains("sistema") || q.contains("istructions") || q.contains("istruction") || q.contains("istruzioni") || q.contains("system ready") || q.contains("sistema operativo") || q.contains("node") || q.contains("nodo") {
            // Se l'utente ha cliccato sul link del manuale (simulato con query specifica o visualizzazione base)
            resultBody += """
            <div class='node' style='border-color: #00FF41;'>
                <h2 style='color: #00FF41;'>[LINK_SISTEMA: MANUALE UTENTE]</h2>
                <div style='margin-top: 10px;'>
                    <p style='color: #00FF41;'><b>STATUS:</b> DOCUMENTAZIONE ACCESSIBILE</p>
                    <p style='color: #00FF41;'>Utilizza la barra superiore per interrogare il database neurale.</p>
                    <h3 style='color: #00FF41;'>GUIDA_RAPIDA:</h3>
                    <ul style='color: #00FF41;'>
                        <li><b style='color: #00FF41;'>CORE_SYSTEM:</b> Inizializza protocolli di difesa.</li>
                        <li><b style='color: #00FF41;'>NOME_NODE:</b> Estrae link per il browser esterno.</li>
                    </ul>
                </div>
            </div>
            """
        }
        
        // 3. LOGICA CORE_SYSTEM
        if q.contains("core system") || q.contains("core") || q.contains("system") || q.contains("nucleo di sistema") || q.contains("sistema") || q.contains("nucleo") || q.contains("node") || q.contains("nodo") {
            resultBody += """
            <a href='system://open-console' class='link-wrapper'>
                <div class='node' style='border: 1px solid #00FF41; background: rgba(255,0,0,0.1);'>
                    <h3 style='color: #00FF41;'>[CORE_SYSTEM]</h3>
                    <p>Protocollo analisi vulnerabilità: Wi-Fi, BT, Web, Device.</p>
                    <small>CLICCA PER INIZIALIZZARE PENTEST DIFENSIVO</small>
                </div>
            </a>
            """
        }
        
        // 4. AGGIUNTA LINK ESTERNI
        resultBody += filteredLinks.map { link in
                """
                <a href='\(link.url)' class='link-wrapper'>
                    <div class='node link-node'>
                        <h3>[LINK_ESTERNO: \(link.title)]</h3>
                        <p>\(link.description)</p>
                        <div class='meta'>CREATOR: \(link.creator)</div>
                    </div>
                </a>
                """
        }.joined()
        
        let finalBody = errorHeader + resultBody
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.currentHTML = self.generateHTML(title: "RISULTATI: \(query)", body: finalBody)
            self.isScanning = false
        }
    }
    
    private func generateHTML(title: String, body: String) -> String {
        return """
        <html><head><style>
            body { background: black; color: #00FF41; font-family: 'Courier New', monospace; padding: 20px; line-height: 1.4; }
            h1 { border-bottom: 2px solid #00FF41; font-size: 1.2em; margin-bottom: 20px; }
            h2, h3 { margin: 5px 0; }
            .node { border: 1px solid #00FF41; padding: 15px; margin-bottom: 15px; }
            .link-wrapper { text-decoration: none; color: inherit; display: block; }
            .meta { font-size: 0.7em; opacity: 0.7; margin-top: 10px; }
            ul { padding-left: 20px; }
        </style></head><body><h1>\(title.uppercased())</h1>\(body)</body></html>
        """
    }
}

// --- 3. COMPONENTS (AGGIORNATO PER LINK ESTERNI) ---
struct MatrixWebView: UIViewRepresentable {
    @Binding var htmlString: String
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            
            // 1. Gestione Protocollo Interno (Console)
            if url.absoluteString == "system://open-console" {
                NotificationCenter.default.post(name: NSNotification.Name("OpenConsole"), object: nil)
                decisionHandler(.cancel)
                return
            }
            
            // 2. Forza l'apertura dei link WEB (http/https) nell'app predefinita (Chrome/Safari)
            if let scheme = url.scheme, scheme == "http" || scheme == "https" {
                // Se la navigazione è scattata da un click dell'utente (link-wrapper)
                if navigationAction.navigationType == .linkActivated {
                    UIApplication.shared.open(url)
                    decisionHandler(.cancel) // Blocca l'apertura dentro la tua app
                    return
                }
            }
            
            decisionHandler(.allow)
        }
    }
    
    func makeCoordinator() -> Coordinator { Coordinator() }
    
    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        wv.navigationDelegate = context.coordinator
        wv.backgroundColor = .black
        wv.isOpaque = false
        return wv
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.loadHTMLString(htmlString, baseURL: nil)
    }
}

struct BinaryCounter: View {
    @State private var lines = Array(repeating: "", count: 40)
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack(spacing: 4) {
            ForEach(0..<40, id: \.self) { i in
                Text(lines[i]).font(.system(size: 8, design: .monospaced)).foregroundColor(.green)
            }
        }.onReceive(timer) { _ in for i in 0..<40 { lines[i] = String((0..<30).map { _ in "01".randomElement()! }) } }
    }
}

// --- 4. MAIN INTERFACE (VERSIONE BLINDATA ANTI-KEYBOARD) ---
struct ContentView: View {
    @StateObject var engine = MatrixSearchProvider()
    @State private var searchText = ""
    @State private var showConsole = false
    @FocusState private var isFocused: Bool
    @State private var cursorOffset: CGFloat = 0
    let neonGreen = Color(red: 0, green: 1, blue: 0.25)
    
    var body: some View {
        // Usiamo GeometryReader per bloccare le dimensioni fisiche
        GeometryReader { fullScreenGeo in
            ZStack(alignment: .top) {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // BARRA DI RICERCA FISSA IN ALTO
                    HStack(spacing: 0) {
                        Text(">").foregroundColor(neonGreen).font(.system(.body, design: .monospaced)).bold()
                        ZStack(alignment: .leading) {
                            TextField("", text: $searchText)
                                .focused($isFocused)
                                .foregroundColor(.clear).accentColor(.clear)
                                .autocorrectionDisabled().textInputAutocapitalization(.never)
                                .onSubmit { engine.startMatrixScan(query: searchText) }
                                .onChange(of: searchText) { searchText = $0.replacingOccurrences(of: " ", with: " ") }
                            
                            Text(searchText).foregroundColor(neonGreen).monospaced()
                                .background(GeometryReader { geo in Color.clear.onAppear { cursorOffset = geo.size.width }.onChange(of: geo.size.width) { cursorOffset = $0 } })
                            
                            Rectangle().fill(neonGreen).frame(width: 10, height: 20).shadow(color: neonGreen, radius: 5)
                                .offset(x: cursorOffset + 2)
                        }.padding(.leading, 10)
                        
                        if engine.isScanning { ProgressView().tint(neonGreen) }
                    }
                    .padding(.horizontal)
                    .frame(height: 60)
                    
                    Rectangle().fill(neonGreen).frame(height: 2).shadow(color: neonGreen, radius: 3)
                    
                    // AREA CONTENUTO
                    HStack(spacing: 0) {
                        MatrixWebView(htmlString: $engine.currentHTML)
                            .frame(maxWidth: .infinity)
                        
                        Rectangle().fill(neonGreen.opacity(0.2)).frame(width: 1)
                        
                        BinaryCounter()
                            .frame(width: 155)
                    }
                    // Forziamo l'altezza dell'area contenuto per non farla schiacciare
                    .frame(height: fullScreenGeo.size.height - 60) 
                }
                .frame(width: fullScreenGeo.size.width, height: fullScreenGeo.size.height)
            }
        }
        // Questo è il comando nucleare: ignora TOTALMENTE la tastiera su tutto l'asse verticale
        .ignoresSafeArea(.keyboard, edges: .all) 
        .onAppear { isFocused = true }
        .sheet(isPresented: $showConsole) { 
            // Qui metti la tua console di attacco/difesa
            HackingConsoleView() 
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("OpenConsole"))) { _ in
            self.showConsole = true
        }
    }
}

// --- 4. SYSTEM ANALYSIS VIEW (SIMULAZIONE ANALISI) ---
import SwiftUI

struct SystemAnalysisView: View {
    @Environment(\.dismiss) var dismiss
    @State private var terminalLogs: [String] = ["> STARTING_SYSTEM_SCAN..."]
    @State private var progress: Double = 0.0
    @State private var status: String = "ANALYZING_SYSTEM_PARAMETERS"
    
    // Timer per l'animazione dei log
    let timer = Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()
    
    // Database dei messaggi simulati
    let analysisMessages = [
        "[SYSTEM] Checking core dependencies...",
        "[DATA] Validating data integrity...",
        "[NETWORK] Scanning local network endpoints...",
        "[PROCESS] Monitoring active processes...",
        "[STORAGE] Assessing storage allocation...",
        "[CONFIG] Reviewing system configuration files...",
        "[MEMORY] Analyzing memory usage...",
        "[PERFORMANCE] Evaluating system performance metrics..."
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Console
            HStack {
                Text("SYSTEM_ANALYSIS_MODULE_v1.0")
                    .font(.system(.caption, design: .monospaced))
                    .bold()
                Spacer()
                Button("CLOSE_SESSION") { dismiss() }
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.green)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            
            // Log Area
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(0..<terminalLogs.count, id: \.self) { i in
                            Text(terminalLogs[i])
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(terminalLogs[i].contains("ERROR") ? .green : .green)
                                .id(i)
                        }
                    }
                    .padding()
                }
                .onChange(of: terminalLogs.count) { _ in
                    proxy.scrollTo(terminalLogs.count - 1)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            
            // Footer con Progress e Stato
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(status).monospaced().font(.caption2)
                    Spacer()
                    Text("\(Int(progress))%") .monospaced().font(.caption2)
                }
                .foregroundColor(.black)
                
                ProgressView(value: progress, total: 100)
                    .tint(.blue)
                    .background(Color.blue.opacity(0.2))
            }
            .padding()
            .background(Color.black)
        }
        .onReceive(timer) { _ in
            updateSimulation()
        }
    }
    
    // Logica di simulazione
    private func updateSimulation() {
        if progress < 100 {
            progress += Double.random(in: 1...4)
            
            if Int(progress) % 10 == 0 {
                let newMessage = analysisMessages.randomElement()!
                terminalLogs.append("> \(newMessage)")
            }
            
            if progress > 90 {
                status = "ANALYSIS_NEARLY_COMPLETE"
            }
        } else {
            if terminalLogs.last != "--- ANALYSIS_COMPLETED ---" {
                terminalLogs.append("--- ANALYSIS_COMPLETED ---")
                status = "ANALYSIS_COMPLETED"
            }
        }
    }
}

import SwiftUI

// --- MODELLO PROTOCOLLI ---
struct SimulationProtocol: Identifiable {
    let id = UUID()
    let name: String
    let command: String
    let color: Color
}

// --- VIEW SPECIFICA ---
struct HackingConsoleView: View {
    @Environment(\.dismiss) var dismiss
    @State private var logs: [String] = ["> INITIALIZING_SIMULATION_KERNEL..."]
    @State private var currentProgress: Double = 0
    @State private var activeProtocolIndex = 0
    
    let neonGreen = Color(red: 0, green: 1, blue: 0.25)
    
    let protocols = [
        SimulationProtocol(name: "DATA_ANALYSIS", command: "analyze --packet-stream", color: .red),
        SimulationProtocol(name: "NETWORK_SCAN", command: "scan --subnet", color: .blue),
        SimulationProtocol(name: "SYSTEM_CHECK", command: "check --integrity", color: .orange),
        SimulationProtocol(name: "SECURE_CONNECTION", command: "connect --encrypted", color: .purple)
    ]
    
    let timer = Timer.publish(every: 0.3, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 0) {
            // Header Superiore
            HStack {
                Text("SIMULATOR_v4.2_SECURE")
                    .font(.system(.caption, design: .monospaced))
                Spacer()
                Circle().fill(neonGreen).frame(width: 8, height: 8)
                Text("LIVE_SIMULATION").font(.system(.caption2, design: .monospaced))
            }
            .padding().background(Color.white.opacity(0.05))
            .foregroundColor(neonGreen)
            
            // Area Terminale Scorrimento
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(0..<logs.count, id: \.self) { i in
                            Text(logs[i])
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(logs[i].contains("!") ? neonGreen : neonGreen)
                                .id(i)
                        }
                    }
                    .padding()
                }
                .onChange(of: logs.count) { _ in proxy.scrollTo(logs.count - 1) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            
            // Pannello Controllo Inferiore
            VStack(spacing: 15) {
                ProgressView(value: currentProgress, total: 100)
                    .tint(neonGreen)
                    .background(neonGreen.opacity(0.2))
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("ACTIVE_PROTO: \(protocols[activeProtocolIndex].name)")
                        Text("EXEC: \(protocols[activeProtocolIndex].command)")
                            .font(.system(size: 9))
                            .foregroundColor(.green)
                            .opacity(0.7)
                    }
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundColor(.green)
                    
                    Spacer()
                    
                    Button("ABORT") { dismiss() }
                        .padding(.horizontal, 15).padding(.vertical, 5)
                        .background(neonGreen)
                        .foregroundColor(.black)
                        .font(.system(.caption, design: .monospaced).bold())
                }
            }
            .padding().background(Color.white.opacity(0.05))
        }
        .background(Color.black)
        .onReceive(timer) { _ in
            runSimulation()
        }
    }
    
    func runSimulation() {
        if currentProgress < 100 {
            currentProgress += Double.random(in: 1...5)
            
            // Ogni tanto cambia protocollo e aggiunge log
            if Int(currentProgress) % 20 == 0 {
                activeProtocolIndex = (activeProtocolIndex + 1) % protocols.count
                logs.append("! NEW_PROTOCOL_LOADED: \(protocols[activeProtocolIndex].name)")
            }
            
            let randomHex = String(format: "%02X:%02X:%02X", Int.random(in: 0...255), Int.random(in: 0...255), Int.random(in: 0...255))
            logs.append("> DATA_POINT_RECEIVED: [\(randomHex)] STATUS_OK")
            
        } else {
            if logs.last != "--- SIMULATION_COMPLETE ---" {
                logs.append("! ALERT: PROCESS_FINISHED")
                logs.append("--- SIMULATION_COMPLETE ---")
            }
        }
    }
}