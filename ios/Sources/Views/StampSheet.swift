import SwiftUI
import PhotosUI

struct StampSheet: View {
    var onSubmit: (Stamp) -> Void
    @Environment(\.dismiss) private var dismiss

    private enum Mode: String, CaseIterable, Identifiable {
        case photo = "📷 拍一张", note = "✍️ 记一句", mood = "😌 选心情"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .mood
    @State private var stamp = Stamp()
    @State private var pickerItem: PhotosPickerItem?
    @State private var photoPreview: UIImage?
    @State private var showCamera = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("留下一个印记").font(.title3.bold())
            Text("三选一即可点亮").font(.footnote).foregroundStyle(Color.dim)

            Picker("印记", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            Group {
                switch mode {
                case .photo: photoPane
                case .note: notePane
                case .mood: moodPane
                }
            }
            .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)

            HStack(spacing: 10) {
                Button("取消") { dismiss() }
                    .buttonStyle(GoldButtonStyle(ghost: true))
                Button("点亮") { onSubmit(stamp) }
                    .buttonStyle(GoldButtonStyle())
                    .disabled(!stamp.isValid)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: 0x1C1C1F).ignoresSafeArea())
        .onChange(of: pickerItem) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else { return }
                setPhoto(image)
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { setPhoto($0) }.ignoresSafeArea()
        }
    }

    private func setPhoto(_ image: UIImage) {
        photoPreview = image
        stamp.photoData = image.jpegResized()
    }

    private var photoPane: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label("从相册选择", systemImage: "photo")
                }
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button { showCamera = true } label: { Label("拍照", systemImage: "camera") }
                }
            }
            .buttonStyle(.bordered)
            .tint(.gold)
            if let photoPreview {
                Image(uiImage: photoPreview)
                    .resizable().scaledToFit()
                    .frame(maxHeight: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var notePane: some View {
        TextField("不超过 20 个字", text: $stamp.note)
            .textFieldStyle(.roundedBorder)
            .onChange(of: stamp.note) { _, new in
                if new.count > 20 { stamp.note = String(new.prefix(20)) }
            }
    }

    private var moodPane: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(Mood.allCases) { mood in
                Button {
                    Haptics.tap()
                    stamp.mood = mood
                } label: {
                    Text("\(mood.rawValue) \(mood.label)")
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(stamp.mood == mood ? Color.gold.opacity(0.18) : .clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(stamp.mood == mood ? Color.gold : Color.white.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
