import SwiftUI

struct AppInfoView: View {
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                    }
                }

                Section {
                    NavigationLink(destination: Text("Suggestion Form (implement)")) {
                        Label("Suggestion", systemImage: "lightbulb")
                    }
                    NavigationLink(destination: Text("Report a bug (implement)")) {
                        Label("Report bug", systemImage: "exclamationmark.triangle")
                    }
                    Button {
                        // share app link logic here
                        shareApp()
                    } label: {
                        Label("Share App", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        rateApp()
                    } label: {
                        Label("Rate App", systemImage: "star")
                    }
                    NavigationLink(destination: Text("FAQs content...")) {
                        Label("FAQs", systemImage: "questionmark.circle")
                    }
                }
            }
            .navigationTitle("App Info")
        }
    }

    private func shareApp() {
        // implement UIActivityViewController in UIKit wrapper if needed
        print("Share tapped")
    }

    private func rateApp() {
        // open App Store link if available
        print("Rate tapped")
    }
}
