import Foundation

struct Reservation: Identifiable, Codable {
    var id: String
    var room: Room?
    var roomId: String?
    var customer: Customer?
    var customerId: String?
    var checkInDate: String
    var checkOutDate: String
    var status: String

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case room, customer, checkInDate, checkOutDate, status
    }

    // Custom decode: backend may return populated room/customer objects
    // or just plain ids depending on the endpoint.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        checkInDate = try container.decode(String.self, forKey: .checkInDate)
        checkOutDate = try container.decode(String.self, forKey: .checkOutDate)
        status = try container.decodeIfPresent(String.self, forKey: .status) ?? "pending"

        if let populatedRoom = try? container.decode(Room.self, forKey: .room) {
            room = populatedRoom
            roomId = populatedRoom.id
        } else {
            roomId = try? container.decode(String.self, forKey: .room)
        }

        if let populatedCustomer = try? container.decode(Customer.self, forKey: .customer) {
            customer = populatedCustomer
            customerId = populatedCustomer.id
        } else {
            customerId = try? container.decode(String.self, forKey: .customer)
        }
    }
}

struct ReservationPayload: Codable {
    var room: String
    var customer: String
    var checkInDate: String
    var checkOutDate: String
    var status: String
}
