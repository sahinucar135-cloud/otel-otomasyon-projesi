import SwiftUI

struct RoomFormView: View {
    var existingRoom: Room?
    var onSaved: () async -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var roomNumber: String = ""
    @State private var type: String = ""
    @State private var pricePerNight: String = ""
    @State private var capacity: String = ""
    @State private var isAvailable: Bool = true
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Oda Bilgileri") {
                TextField("Oda Numarası", text: $roomNumber)
                TextField("Tip (single/double/suite)", text: $type)
                TextField("Gecelik Fiyat", text: $pricePerNight)
                    .keyboardType(.decimalPad)
                TextField("Kapasite", text: $capacity)
                    .keyboardType(.numberPad)
                Toggle("Müsait", isOn: $isAvailable)
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .navigationTitle(existingRoom == nil ? "Yeni Oda" : "Odayı Düzenle")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Kaydet") { Task { await save() } }
            }
        }
        .onAppear {
            if let room = existingRoom {
                roomNumber = room.roomNumber
                type = room.type
                pricePerNight = String(room.pricePerNight)
                capacity = String(room.capacity)
                isAvailable = room.isAvailable
            }
        }
    }

    private func save() async {
        guard let price = Double(pricePerNight), let cap = Int(capacity) else {
            errorMessage = "Fiyat ve kapasite sayısal olmalı"
            return
        }
        let payload = RoomPayload(
            roomNumber: roomNumber,
            type: type,
            pricePerNight: price,
            capacity: cap,
            isAvailable: isAvailable
        )
        do {
            if let room = existingRoom {
                _ = try await APIService.shared.updateRoom(id: room.id, payload)
            } else {
                _ = try await APIService.shared.createRoom(payload)
            }
            await onSaved()
            dismiss()
        } catch {
            errorMessage = "Kaydedilemedi: \(error.localizedDescription)"
        }
    }
}

#Preview {
    NavigationStack { RoomFormView(existingRoom: nil) { } }
}
