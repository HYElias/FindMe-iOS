import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct SavedItemsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedItem.createdAt, order: .reverse) private var items: [SavedItem]
    @State private var showAdd = false
    @State private var editingItem: SavedItem?
    @State private var showError = false

    var body: some View {
        List {
            Section {
                Button { showAdd = true } label: {
                    Label("새 물건 등록", systemImage: "plus.circle.fill")
                }
                Text("물건 등록은 선택 사항이에요. 등록하지 않은 물건도 홈에서 찾을 수 있어요.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("등록된 물건") {
                if items.isEmpty {
                    Text("자주 잃어버리는 물건을 등록해 보세요.").foregroundStyle(.secondary)
                }
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            if let data = item.photoData, let photo = UIImage(data: data) {
                                Image(uiImage: photo)
                                    .resizable().scaledToFill()
                                    .frame(width: 66, height: 66).clipShape(RoundedRectangle(cornerRadius: 10))
                            } else {
                                Image(systemName: "shippingbox")
                                    .frame(width: 66, height: 66)
                                    .background(Color.gray.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                Text(item.name).font(.headline)
                                if !item.details.isEmpty { Text(item.details).font(.caption) }
                                if !item.usualPlace.isEmpty {
                                    Text("평소 장소: \(item.usualPlace)").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        HStack {
                            NavigationLink("이 물건 찾기") { InterviewView(itemName: item.name) }
                                .buttonStyle(.borderedProminent)
                            Button("수정") { editingItem = item }
                                .buttonStyle(.bordered)
                        }
                        .font(.caption)
                    }
                    .padding(.vertical, 5)
                    .swipeActions {
                        Button("삭제", role: .destructive) { delete(item) }
                    }
                }
            }
        }
        .navigationTitle("내 물건")
        .sheet(isPresented: $showAdd) { SavedItemEditor(item: nil) }
        .sheet(item: $editingItem) { item in SavedItemEditor(item: item) }
        .alert("삭제할 수 없어요", isPresented: $showError) {
            Button("확인", role: .cancel) { }
        }
    }

    private func delete(_ item: SavedItem) {
        modelContext.delete(item)
        do { try modelContext.save() }
        catch { showError = true }
    }
}

struct SavedItemEditor: View {
    let item: SavedItem?
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var details: String
    @State private var usualPlace: String
    @State private var photoData: Data?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showError = false

    init(item: SavedItem?) {
        self.item = item
        _name = State(initialValue: item?.name ?? "")
        _details = State(initialValue: item?.details ?? "")
        _usualPlace = State(initialValue: item?.usualPlace ?? "")
        _photoData = State(initialValue: item?.photoData)
    }

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("물건 정보") {
                    TextField("물건 이름 (필수)", text: $name)
                    TextField("색상 / 특징 (선택)", text: $details, axis: .vertical)
                        .lineLimit(2...4)
                    TextField("평소 보관 장소 (선택)", text: $usualPlace)
                }
                Section("사진 (선택)") {
                    if let data = photoData, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable().scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 150)
                        Button("사진 지우기", role: .destructive) { photoData = nil }
                    }
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("사진 선택", systemImage: "photo.on.rectangle")
                    }
                    Text("사진은 크기를 줄여 기기에 저장해요. 사진만으로 실제 물건의 위치를 추적하지는 않아요.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(item == nil ? "물건 등록" : "물건 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("취소") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") { save() }.disabled(cleanName.isEmpty)
                }
            }
            .onChange(of: selectedPhoto) { newValue in
                guard let newValue else { return }
                Task {
                    if let data = try? await newValue.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        let width: CGFloat = 600
                        let scale = min(1, width / max(image.size.width, image.size.height))
                        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                        let renderer = UIGraphicsImageRenderer(size: size)
                        let downsized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
                        photoData = downsized.jpegData(compressionQuality: 0.72)
                    }
                }
            }
            .alert("저장하지 못했어요", isPresented: $showError) {
                Button("확인", role: .cancel) { }
            }
        }
    }

    private func save() {
        if let item {
            let before = (item.name, item.details, item.usualPlace, item.photoData)
            item.name = cleanName
            item.details = details
            item.usualPlace = usualPlace
            item.photoData = photoData
            do { try modelContext.save(); dismiss() }
            catch {
                item.name = before.0; item.details = before.1
                item.usualPlace = before.2; item.photoData = before.3
                showError = true
            }
        } else {
            let new = SavedItem(name: cleanName, details: details,
                                usualPlace: usualPlace, photoData: photoData)
            modelContext.insert(new)
            do { try modelContext.save(); dismiss() }
            catch { modelContext.delete(new); showError = true }
        }
    }
}
