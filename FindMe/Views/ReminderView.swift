import SwiftUI
import SwiftData

struct ReminderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ReminderRule.createdAt, order: .reverse) private var rules: [ReminderRule]
    @State private var showAdd = false
    @State private var newItemName = ""
    @State private var newTime: Date = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    @State private var notice = ""
    @State private var showNotice = false

    var body: some View {
        List {
            Section {
                Button { showAdd = true } label: {
                    Label("매일 확인 알림 추가", systemImage: "plus.circle.fill")
                }
                Button { Task { await testNotification() } } label: {
                    Label("5초 후 테스트 알림", systemImage: "bell.badge")
                }
                Text("알림을 사용하려면 iOS의 알림 권한이 필요해요. 테스트는 기기 설정에 따라 표시되지 않을 수 있어요.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            Section("예약된 알림") {
                if rules.isEmpty {
                    Text("아직 설정된 알림이 없어요.").foregroundStyle(.secondary)
                }
                ForEach(rules) { rule in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(rule.itemName).font(.headline)
                        Text(String(format: "매일 %02d:%02d", rule.hour, rule.minute))
                            .font(.subheadline).foregroundStyle(.secondary)
                        Toggle("알림 켜기", isOn: Binding(
                            get: { rule.isEnabled },
                            set: { wanted in Task { await toggle(rule, to: wanted) } }
                        ))
                    }
                    .swipeActions {
                        Button("삭제", role: .destructive) { remove(rule) }
                    }
                }
            }
        }
        .navigationTitle("예방 알림")
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    Section("확인할 물건") {
                        TextField("예: 이어폰과 지갑", text: $newItemName)
                    }
                    Section("알림 시간") {
                        DatePicker("매일 확인", selection: $newTime, displayedComponents: .hourAndMinute)
                    }
                }
                .navigationTitle("알림 추가")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("취소") { showAdd = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("저장") { Task { await addRule() } }
                            .disabled(newItemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .alert("알림 안내", isPresented: $showNotice) {
            Button("확인", role: .cancel) { }
        } message: { Text(notice) }
    }

    private func addRule() async {
        let components = Calendar.current.dateComponents([.hour, .minute], from: newTime)
        let rule = ReminderRule(itemName: newItemName.trimmingCharacters(in: .whitespacesAndNewlines),
                                hour: components.hour ?? 8, minute: components.minute ?? 0)
        do {
            guard try await ReminderService.schedule(rule) else {
                show("알림이 허용되지 않았어요. iPhone 설정에서 FindMe의 알림 권한을 켜 주세요.")
                return
            }
            modelContext.insert(rule)
            do {
                try modelContext.save()
                newItemName = ""
                showAdd = false
            } catch {
                modelContext.delete(rule)
                ReminderService.remove(rule)
                show("설정을 저장하지 못했어요: \(error.localizedDescription)")
            }
        } catch { show("알림 등록 실패: \(error.localizedDescription)") }
    }

    private func toggle(_ rule: ReminderRule, to wanted: Bool) async {
        let old = rule.isEnabled
        rule.isEnabled = wanted
        do {
            let allowed = try await ReminderService.schedule(rule)
            guard allowed else { rule.isEnabled = old; show("알림 권한이 꺼져 있어요."); return }
            try modelContext.save()
        } catch {
            rule.isEnabled = old
            if old { _ = try? await ReminderService.schedule(rule) }
            show("알림을 변경하지 못했어요: \(error.localizedDescription)")
        }
    }

    private func remove(_ rule: ReminderRule) {
        ReminderService.remove(rule)
        modelContext.delete(rule)
        do { try modelContext.save() }
        catch { show("알림을 삭제하지 못했어요.") }
    }

    private func testNotification() async {
        do {
            let allowed = try await ReminderService.test()
            show(allowed ? "5초 후 테스트 알림을 예약했어요." : "알림 권한이 꺼져 있어요. iPhone 설정에서 허용해 주세요.")
        } catch { show("테스트 알림을 예약하지 못했어요: \(error.localizedDescription)") }
    }
    private func show(_ value: String) { notice = value; showNotice = true }
}
