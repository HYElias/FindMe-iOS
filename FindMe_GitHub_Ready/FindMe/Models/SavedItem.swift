import Foundation
import SwiftData

@Model
final class SavedItem {
    var id: UUID
    var name: String
    var details: String
    var usualPlace: String
    var photoData: Data?
    var createdAt: Date

    init(name: String, details: String = "", usualPlace: String = "", photoData: Data? = nil) {
        self.id = UUID()
        self.name = name
        self.details = details
        self.usualPlace = usualPlace
        self.photoData = photoData
        self.createdAt = Date()
    }
}

@Model
final class ReminderRule {
    var id: UUID
    var itemName: String
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var createdAt: Date

    init(itemName: String, hour: Int, minute: Int, isEnabled: Bool = true) {
        self.id = UUID()
        self.itemName = itemName
        self.hour = hour
        self.minute = minute
        self.isEnabled = isEnabled
        self.createdAt = Date()
    }
}
