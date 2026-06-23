import Foundation

enum APIError: Error {
    case invalidURL
    case requestFailed
    case decodingFailed
}

final class APIService {
    static let shared = APIService()

    // iOS Simulator -> host machine's localhost
    private let baseURL = "http://localhost:3000/api"

    private init() {}

    // MARK: - Generic helpers

    private func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body = body {
            req.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: req)

        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError.requestFailed
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }

    private func requestNoContent(path: String, method: String) async throws {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        let (_, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError.requestFailed
        }
    }

    // MARK: - Rooms

    func fetchRooms() async throws -> [Room] {
        struct RoomsResponse: Decodable { let source: String; let data: [Room] }
        let resp: RoomsResponse = try await request(path: "/rooms")
        return resp.data
    }

    func createRoom(_ payload: RoomPayload) async throws -> Room {
        try await request(path: "/rooms", method: "POST", body: payload)
    }

    func updateRoom(id: String, _ payload: RoomPayload) async throws -> Room {
        try await request(path: "/rooms/\(id)", method: "PUT", body: payload)
    }

    func deleteRoom(id: String) async throws {
        try await requestNoContent(path: "/rooms/\(id)", method: "DELETE")
    }

    // MARK: - Customers

    func fetchCustomers() async throws -> [Customer] {
        try await request(path: "/customers")
    }

    func createCustomer(_ payload: CustomerPayload) async throws -> Customer {
        try await request(path: "/customers", method: "POST", body: payload)
    }

    func updateCustomer(id: String, _ payload: CustomerPayload) async throws -> Customer {
        try await request(path: "/customers/\(id)", method: "PUT", body: payload)
    }

    func deleteCustomer(id: String) async throws {
        try await requestNoContent(path: "/customers/\(id)", method: "DELETE")
    }

    // MARK: - Reservations

    func fetchReservations() async throws -> [Reservation] {
        try await request(path: "/reservations")
    }

    func createReservation(_ payload: ReservationPayload) async throws -> Reservation {
        try await request(path: "/reservations", method: "POST", body: payload)
    }

    func updateReservation(id: String, _ payload: ReservationPayload) async throws -> Reservation {
        try await request(path: "/reservations/\(id)", method: "PUT", body: payload)
    }

    func deleteReservation(id: String) async throws {
        try await requestNoContent(path: "/reservations/\(id)", method: "DELETE")
    }
}
