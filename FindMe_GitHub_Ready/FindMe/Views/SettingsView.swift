import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var records: [SearchRecord]
    @State private var showDeleteConfirmation = false
    @State private var showDeleteError = false

    var body: some View {
        Form {
            Section("예방 알림") {
                NavigationLink { ReminderView() } label: {
                    Label("매일 소지품 확인 알림", systemImage: "bell")
                }
            }
            Section("앱 정보") {
                LabeledContent("버전", value: "2.5 (통합 기능)")
                Text("맞춤 질문·추천은 기기 안에서 실행하는 규칙 기반 기능이에요. 생성형 AI 및 물건의 실제 위치 추적은 포함되어 있지 않아요.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text("탐색 기록, 등록 물건과 사진은 이 기기에 저장돼요. 알림은 iOS에 예약됩니다.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("개인정보 관리") {
                Button("모든 탐색 기록 삭제", role: .destructive) {
                    showDeleteConfirmation = true
                }
                Text("이 작업은 탐색 기록만 삭제해요. 등록한 물건과 알림은 유지돼요.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("설정")
        .confirmationDialog("모든 탐색 기록을 삭제할까요?", isPresented: $showDeleteConfirmation,
                            titleVisibility: .visible) {
            Button("기록 전체 삭제", role: .destructive) {
                for record in records { modelContext.delete(record) }
                do { try modelContext.save() }
                catch { showDeleteError = true }
            }
        } message: { Text("삭제한 탐색 기록은 복구할 수 없어요.") }
        .alert("기록을 삭제하지 못했어요", isPresented: $showDeleteError) {
            Button("확인", role: .cancel) { }
        }
    }
}
