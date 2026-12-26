import SwiftUI
import PhotosUI
import UIKit

struct ContentView: View {
    @State private var quote = AppStorageStore.defaults.string(forKey: "quote") ?? ""
    @State private var weatherCity = AppStorageStore.defaults.string(forKey: "weatherCity") ?? ""
    @State private var weatherTemp = AppStorageStore.defaults.string(forKey: "weatherTemp") ?? ""
    @State private var weatherCondition = AppStorageStore.defaults.string(forKey: "weatherCondition") ?? ""
    @State private var tasks = [
        (AppStorageStore.defaults.string(forKey: "taskOne") ?? "", "taskOne", "taskOneDone"),
        (AppStorageStore.defaults.string(forKey: "taskTwo") ?? "", "taskTwo", "taskTwoDone"),
        (AppStorageStore.defaults.string(forKey: "taskThree") ?? "", "taskThree", "taskThreeDone")
    ]
    @State private var taskDone = [
        AppStorageStore.defaults.bool(forKey: "taskOneDone"),
        AppStorageStore.defaults.bool(forKey: "taskTwoDone"),
        AppStorageStore.defaults.bool(forKey: "taskThreeDone")
    ]
    @State private var countdownTitle = AppStorageStore.defaults.string(forKey: "countdownTitle") ?? ""
    @State private var countdownDate = Date()
    @State private var shortcutName = AppStorageStore.defaults.string(forKey: "shortcutName") ?? ""
    @State private var shortcutURL = AppStorageStore.defaults.string(forKey: "shortcutURL") ?? ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    var body: some NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                widgetPreviewSection
                settingsSection
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Aura Widgets")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Kaydet") { save() }
            }
        }
        .onAppear {
            loadCountdown()
            photoData = AppStorageStore.defaults.data(forKey: "selectedPhoto")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Kişisel widget merkeziniz")
                .font(.title2.weight(.bold))
            Text("Değerleri düzenleyin ve Ana Ekran'a Aura Widget'ı ekleyin.")
                .foregroundStyle(.secondary)
        }
    }

    private var widgetPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Koleksiyon")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                PreviewCard(title: "Saat", subtitle: "Tarih & canlı saat", colors: [.indigo, .purple])
                PreviewCard(title: "Motivasyon", subtitle: "Günün sözü", colors: [.orange, .pink])
                PreviewCard(title: "Hava", subtitle: "Anlık görünüm", colors: [.cyan, .blue])
                PreviewCard(title: "Pil", subtitle: "Canlı durum", colors: [.green, .mint])
                PreviewCard(title: "Takvim", subtitle: "Etkinlik & tarih", colors: [.red, .orange])
                PreviewCard(title: "Görevler", subtitle: "Günlük checklist", colors: [.teal, .cyan])
                PreviewCard(title: "Geri Sayım", subtitle: "Özel anınız", colors: [.pink, .purple])
                PreviewCard(title: "Fotoğraf", subtitle: "Favori kare", colors: [.yellow, .orange])
            }
        }
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("İçerik")
                .font(.headline)

            SettingsCard(title: "Motivasyon") {
                TextField("Günün sözü", text: $quote)
            }

            SettingsCard(title: "Hava") {
                TextField("Şehir", text: $weatherCity)
                TextField("Sıcaklık", text: $weatherTemp)
                TextField("Durum", text: $weatherCondition)
            }

            SettingsCard(title: "Görevler") {
                ForEach(tasks.indices, id: \.self) { index in
                    HStack {
                        Toggle("", isOn: $taskDone[index])
                            .labelsHidden()
                        TextField("Görev \(index + 1)", text: Binding(
                            get: { tasks[index].0 },
                            set: { tasks[index].0 = $0 }
                        ))
                    }
                }
            }

            SettingsCard(title: "Geri Sayım") {
                TextField("Başlık", text: $countdownTitle)
                DatePicker("Tarih", selection: $countdownDate, displayedComponents: [.date, .hourAndMinute])
            }

            SettingsCard(title: "Hızlı Kısayol") {
                TextField("Ad", text: $shortcutName)
                TextField("URL", text: $shortcutURL)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
            }

            SettingsCard(title: "Favori Fotoğraf") {
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Fotoğraf Seç", systemImage: "photo.on.rectangle")
                }
                .onChange(of: photoItem) { _, newItem in
                    loadPhoto(newItem)
                }
                if let photoData, let image = UIImage(data: photoData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private func loadCountdown() {
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: AppStorageStore.defaults.string(forKey: "countdownDate") ?? "") {
            countdownDate = date
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data),
               let resized = image.resize(maxDimension: 900),
               let jpeg = resized.jpegData(compressionQuality: 0.82) {
                await MainActor.run {
                    photoData = jpeg
                    AppStorageStore.defaults.set(jpeg, forKey: "selectedPhoto")
                    WidgetRefresh.reloadAll()
                }
            }
        }
    }

    private func save() {
        let defaults = AppStorageStore.defaults
        defaults.set(quote, forKey: "quote")
        defaults.set(weatherCity, forKey: "weatherCity")
        defaults.set(weatherTemp, forKey: "weatherTemp")
        defaults.set(weatherCondition, forKey: "weatherCondition")
        for (index, item) in tasks.enumerated() {
            let (title, key, doneKey) = item
            defaults.set(title, forKey: key)
            defaults.set(taskDone[index], forKey: doneKey)
        }
        defaults.set(countdownTitle, forKey: "countdownTitle")
        defaults.set(ISO8601DateFormatter().string(from: countdownDate), forKey: "countdownDate")
        defaults.set(shortcutName, forKey: "shortcutName")
        defaults.set(shortcutURL, forKey: "shortcutURL")
        WidgetRefresh.reloadAll()
    }
}

struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.subheadline.weight(.semibold))
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

struct PreviewCard: View {
    let title: String
    let subtitle: String
    let colors: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Spacer()
            Text(title).font(.headline)
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing).opacity(0.9))
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}

extension UIImage {
    func resize(maxDimension: CGFloat) -> UIImage? {
        let scale = min(maxDimension / size.width, maxDimension / size.height, 1)
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
