import SwiftUI

struct RoomListView: View {
    @State private var rooms: [Room] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingCreate = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(rooms) { room in
                    NavigationLink(value: room) {
                        VStack(alignment: .leading) {
                            Text("Oda \(room.roomNumber) - \(room.type)")
                                .font(.headline)
                            Text("\(room.pricePerNight, specifier: "%.2f") ₺ / gece • Kapasite: \(room.capacity)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteRoom)
            }
            .navigationTitle("Odalar")
            .navigationDestination(for: Room.self) { room in
                RoomFormView(existingRoom: room) { await loadRooms() }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingCreate = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingCreate) {
                NavigationStack {
                    RoomFormView(existingRoom: nil) { await loadRooms() }
                }
            }
            .task { await loadRooms() }
            .refreshable { await loadRooms() }
            .overlay {
                if isLoading { ProgressView() }
            }
            .alert("Hata", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func loadRooms() async {
        isLoading = true
        defer { isLoading = false }
        do {
            rooms = try await APIService.shared.fetchRooms()
        } catch {
            errorMessage = "Odalar yüklenemedi: \(error.localizedDescription)"
        }
    }

    private func deleteRoom(at offsets: IndexSet) {
        for index in offsets {
            let room = rooms[index]
            Task {
                try? await APIService.shared.deleteRoom(id: room.id)
                await loadRooms()
            }
        }
    }
}

extension Room: Hashable {
    static func == (lhs: Room, rhs: Room) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

#Preview {
    RoomListView()
}
