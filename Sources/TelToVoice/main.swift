import SwiftUI
import AppKit

@main
struct TelToVoiceApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // L'app n'a pas besoin d'être visible
        NSApp.setActivationPolicy(.accessory)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            handleTelURL(url)
        }
    }

    private func handleTelURL(_ url: URL) {
        guard url.scheme == "tel" else { return }

        // Extraire le numéro de téléphone
        let phoneNumber = url.absoluteString
            .replacingOccurrences(of: "tel:", with: "")
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        // Construire l'URL Google Voice
        // Format: https://voice.google.com/u/0/calls?a=nc,%2B33123456789
        let googleVoiceURL = "https://voice.google.com/u/0/calls?a=nc,\(phoneNumber)"

        if let voiceURL = URL(string: googleVoiceURL) {
            NSWorkspace.shared.open(voiceURL)
        }

        // Quitter l'app après avoir ouvert le lien
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            NSApp.terminate(nil)
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "phone.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(.blue)

            Text("Tel to Google Voice")
                .font(.title)

            Text("Cette app redirige automatiquement les liens tel: vers Google Voice.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding()

            Divider()
                .padding()

            VStack(alignment: .leading, spacing: 10) {
                Text("Installation:")
                    .font(.headline)

                Text("1. Compiler l'app avec: ./build-cli.sh")
                Text("2. Installer avec: make install")
                Text("3. Définir comme handler par défaut:")
                    .padding(.top, 5)
                Text("   utiluti url set tel com.jeremiealcaraz.TelToVoice")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .frame(width: 500, height: 500)
        .padding()
    }
}
