import Foundation

// 확률이 아닌 '탐색 우선순위'를 계산하는 오프라인 규칙 엔진.
enum RecommendationEngine {
    static func makeCandidates(item: String, answers: [String],
                               history: [SearchRecord], savedItems: [SavedItem] = []) -> [PlaceCandidate] {
        let combined = answers.joined(separator: " ").lowercased()
        var entries: [String: PlaceCandidate] = [:]

        func add(_ title: String, _ reason: String, _ priority: Int) {
            let key = normalize(title)
            guard !key.isEmpty else { return }
            if var existing = entries[key] {
                existing.priority = min(250, max(existing.priority, priority) + 4)
                if !existing.reason.contains(reason) { existing.reason += " " + reason }
                entries[key] = existing
            } else {
                entries[key] = PlaceCandidate(title: title, reason: reason, priority: priority)
            }
        }

        // 기존 발견 장소: 횟수 + 최근성 + 같은 종류의 물건 여부를 반영.
        let matching = history.filter { record in
            record.status == "발견 완료" && !record.foundPlace.isEmpty &&
            (normalize(record.itemName) == normalize(item) ||
             (AdaptiveQuestionEngine.kind(for: record.itemName) == AdaptiveQuestionEngine.kind(for: item) &&
              AdaptiveQuestionEngine.kind(for: item) != .other))
        }
        var grouped: [String: (place: String, count: Int, newest: Date, exact: Bool)] = [:]
        for record in matching {
            let key = normalize(record.foundPlace)
            let exact = normalize(record.itemName) == normalize(item)
            if var previous = grouped[key] {
                previous.count += 1
                previous.newest = max(previous.newest, record.foundAt ?? record.startedAt)
                previous.exact = previous.exact || exact
                grouped[key] = previous
            } else {
                grouped[key] = (record.foundPlace, 1, record.foundAt ?? record.startedAt, exact)
            }
        }
        for group in grouped.values {
            let recent = Date().timeIntervalSince(group.newest) <= (30 * 24 * 3600)
            let priority = 82 + min(group.count * 9, 45) + (recent ? 13 : 0) + (group.exact ? 10 : 0)
            add(group.place, "과거에 비슷한 물건을 \(group.count)회 발견했어요.\(recent ? " 최근 발견 기록도 있어요." : "")", priority)
        }

        for saved in savedItems where normalize(saved.name) == normalize(item) {
            let usual = saved.usualPlace.trimmingCharacters(in: .whitespacesAndNewlines)
            if !usual.isEmpty { add(usual, "등록해 둔 평소 보관 장소예요.", 118) }
        }

        if hasAny(combined, ["침대", "잠", "누웠", "침실", "이불"]) {
            add("침대 주변과 이불 사이", "침대에서 사용하거나 잠든 단서가 있어요.", 104)
            add("침대 옆 협탁", "침대 근처에 내려놓았을 수 있어요.", 82)
        }
        if hasAny(combined, ["옷", "갈아입", "후드", "외투", "주머니", "바지"]) {
            add("전날 입었던 옷의 주머니", "옷을 갈아입은 단서가 있어요.", 101)
        }
        if hasAny(combined, ["가방", "백팩", "메신저백"]) {
            add("가방 안쪽 수납칸", "가방을 사용하거나 옮긴 단서가 있어요.", 98)
        }
        if hasAny(combined, ["책상", "컴퓨터", "공부"]) { add("책상 위와 서랍", "책상 주변에서 사용한 단서가 있어요.", 91) }
        if hasAny(combined, ["소파", "거실", "쇼파"]) { add("소파 틈과 거실 주변", "거실에서 사용한 단서가 있어요.", 90) }
        if hasAny(combined, ["학교", "강의실", "교실"]) { add("강의실 책상과 자리 주변", "학교에서 사용한 단서가 있어요.", 88) }
        if hasAny(combined, ["주방", "부엌", "식탁"]) { add("식탁과 주방 선반", "주방에서 사용한 단서가 있어요.", 77) }
        if hasAny(combined, ["현관", "신발장"]) { add("현관 신발장과 수납함", "현관과 관련된 단서가 있어요.", 90) }
        if hasAny(combined, ["세탁", "빨래"]) { add("세탁물 바구니와 갈아입은 옷", "빨래 관련 단서가 있어요.", 96) }

        switch AdaptiveQuestionEngine.kind(for: item) {
        case .earphones:
            if hasAny(combined, ["착용", "끼고", "귀에", "잠들"]) {
                add("베개 아래와 침대 틈", "착용 중 빠졌을 수 있어요.", 108)
            }
            if hasAny(combined, ["케이스", "충전"]) { add("이어폰 케이스와 충전 장소", "케이스나 충전을 언급했어요.", 109) }
        case .wallet:
            if hasAny(combined, ["결제", "편의점", "카페", "마트"]) { add("마지막 결제 장소 주변", "지갑을 꺼냈을 수 있어요.", 108) }
            if hasAny(combined, ["버스", "지하철", "교통카드"]) { add("교통카드를 꺼냈던 주머니", "교통수단에서 카드를 사용했을 수 있어요.", 101) }
        case .keys:
            if hasAny(combined, ["집", "현관", "문", "신발장"]) { add("현관 신발장과 열쇠 보관함", "출입문을 이용한 단서가 있어요.", 107) }
            if hasAny(combined, ["차", "주차", "자동차"]) { add("차량 내부와 주차 후 이동 경로", "차량 이용 단서가 있어요.", 91) }
        case .phone:
            if hasAny(combined, ["충전", "충전기"]) { add("충전기와 콘센트 주변", "충전한 기억이 있어요.", 108) }
            if hasAny(combined, ["소파", "침대", "영상"]) { add("쿠션과 이불 아래", "누워서 사용한 단서가 있어요.", 97) }
        case .bag:
            if hasAny(combined, ["카페", "의자", "식당"]) { add("마지막으로 앉았던 의자 주변", "가방을 내려놓았을 수 있어요.", 105) }
            if hasAny(combined, ["버스", "지하철", "차", "택시"]) { add("이동 수단의 좌석 주변", "이동 중 내려놓았을 수 있어요.", 98) }
        case .other:
            break
        }

        add("평소 사용하는 가방", "작은 수납칸을 확인해 보세요.", 48)
        add("평소 입는 옷의 주머니", "주머니에 남아 있는 경우가 있어요.", 44)
        add("책상과 서랍", "작은 소지품을 두기 쉬운 곳이에요.", 39)
        add("침대와 의자 주변", "물건이 가려졌을 수 있어요.", 34)
        return entries.values.sorted { ($0.priority, $0.title) > ($1.priority, $1.title) }
    }

    private static func normalize(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased().replacingOccurrences(of: " ", with: "")
    }
    private static func hasAny(_ value: String, _ terms: [String]) -> Bool {
        terms.contains(where: value.contains)
    }
}
