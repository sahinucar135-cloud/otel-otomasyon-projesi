import Foundation

struct Room: Identifiable, Codable {
    var id: String
    var roomNumber: String
    var type: String
    var pricePerNight: Double
    var capacity: Int
    var isAvailable: Bool

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case roomNumber, type, pricePerNight, capacity, isAvailable
    }
}

// Payload used when creating/updating a room (no id needed)
struct RoomPayload: Codable {
    var roomNumber: String
    var type: String
    var pricePerNight: Double
    var capacity: Int
    var isAvailable: Bool
}
