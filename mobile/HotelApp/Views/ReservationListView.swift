import SwiftUI

struct ReservationListView: View {
    @State private var reservations: [Reservation] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingCreate = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(reservations) { reservation in
                    VStack(alignment: .leading) {
                        Text("Oda: \(reservation.room?.roomNumber ?? reservation.roomId ?? "-")")
                            .font(.headline)
                        Text("Müşteri: \(reservation.customer?.fullName ?? reservation.customerId ?? "-")")
                            .font(.subheadline)
                        Text("\(reservation.checkInDate) → \(reservation.checkOutDate) • \(reservation.status)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete(perform: deleteReservation)
            }
            .navigationTitle("Rezervasyonlar")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingCreate = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingCreate) {
                NavigationStack {
                    ReservationFormView { await loadReservations() }
                }
            }
            .task { await loadReservations() }
            .refreshable { await loadReservations() }
            .overlay { if isLoading { ProgressView() } }
            .alert("Hata", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func loadReservations() async {
        isLoading = true
        defer { isLoading = false }
        do {
            reservations = try await APIService.shared.fetchReservations()
        } catch {
            errorMessage = "Rezervasyonlar yüklenemedi: \(error.localizedDescription)"
        }
    }

    private func deleteReservation(at offsets: IndexSet) {
        for index in offsets {
            let reservation = reservations[index]
            Task {
                try? await APIService.shared.deleteReservation(id: reservation.id)
                await loadReservations()
            }
        }
    }
}

#Preview {
    ReservationListView()
}
