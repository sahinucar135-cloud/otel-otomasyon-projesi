import SwiftUI

struct ReservationFormView: View {
    var onSaved: () async -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var rooms: [Room] = []
    @State private var customers: [Customer] = []
    @State private var selectedRoomId: String = ""
    @State private var selectedCustomerId: String = ""
    @State private var checkInDate = Date()
    @State private var checkOutDate = Date().addingTimeInterval(86400)
    @State private var status = "pending"
    @State private var errorMessage: String?

    private let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f
    }()

    var body: some View {
        Form {
            Section("Oda") {
                Picker("Oda Seç", selection: $selectedRoomId) {
                    ForEach(rooms) { room in
                        Text("Oda \(room.roomNumber)").tag(room.id)
                    }
                }
            }

            Section("Müşteri") {
                Picker("Müşteri Seç", selection: $selectedCustomerId) {
                    ForEach(customers) { customer in
                        Text(customer.fullName).tag(customer.id)
                    }
                }
            }

            Section("Tarihler") {
                DatePicker("Giriş", selection: $checkInDate, displayedComponents: .date)
                DatePicker("Çıkış", selection: $checkOutDate, displayedComponents: .date)
            }

            Section("Durum") {
                Picker("Durum", selection: $status) {
                    Text("Beklemede").tag("pending")
                    Text("Onaylandı").tag("confirmed")
                    Text("İptal").tag("cancelled")
                }
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .navigationTitle("Yeni Rezervasyon")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Kaydet") { Task { await save() } }
            }
        }
        .task {
            async let r = APIService.shared.fetchRooms()
            async let c = APIService.shared.fetchCustomers()
            rooms = (try? await r) ?? []
            customers = (try? await c) ?? []
            selectedRoomId = rooms.first?.id ?? ""
            selectedCustomerId = customers.first?.id ?? ""
        }
    }

    private func save() async {
        guard !selectedRoomId.isEmpty, !selectedCustomerId.isEmpty else {
            errorMessage = "Lütfen oda ve müşteri seçin"
            return
        }
        let payload = ReservationPayload(
            room: selectedRoomId,
            customer: selectedCustomerId,
            checkInDate: isoFormatter.string(from: checkInDate),
            checkOutDate: isoFormatter.string(from: checkOutDate),
            status: status
        )
        do {
            _ = try await APIService.shared.createReservation(payload)
            await onSaved()
            dismiss()
        } catch {
            errorMessage = "Kaydedilemedi: \(error.localizedDescription)"
        }
    }
}

#Preview {
    NavigationStack { ReservationFormView { } }
}
