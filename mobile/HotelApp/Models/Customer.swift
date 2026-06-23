import Foundation

struct Customer: Identifiable, Codable {
    var id: String
    var fullName: String
    var email: String
    var phone: String
    var address: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case fullName, email, phone, address
    }
}

struct CustomerPayload: Codable {
    var fullName: String
    var email: String
    var phone: String
    var address: String?
}
