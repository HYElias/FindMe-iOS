import Foundation
import SwiftData

struct PlaceCandidate: Codable, Identifiable {
    var id: UUID = UUID()
    var title: String
    var reason: String
    var priority: Int
    var status: String = "미확인"
}

@Model
final class SearchRecord {
    var id: UUID
    var itemName: String
    var lastPlace: String
    var lastActivity: String
    var subsequentActivity: String
    var otherClue: String
    var startedAt: Date
    var foundAt: Date?
    var foundPlace: String
    var foundNote: String
    var status: String
    var candidateData: Data

    init(itemName: String, lastPlace: String,
         lastActivity: String, subsequentActivity: String,
         otherClue: String, candidates: [PlaceCandidate]) {
        self.id = UUID()
        self.itemName = itemName
        self.lastPlace = lastPlace
        self.lastActivity = lastActivity
        self.subsequentActivity = subsequentActivity
        self.otherClue = otherClue
        self.startedAt = Date()
        self.foundAt = nil
        self.foundPlace = ""
        self.foundNote = ""
        self.status = "탐색 중"
        self.candidateData = (try? JSONEncoder().encode(candidates)) ?? Data()
    }

    var candidates: [PlaceCandidate] {
        get { (try? JSONDecoder().decode([PlaceCandidate].self, from: candidateData)) ?? [] }
        set { candidateData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }
}
