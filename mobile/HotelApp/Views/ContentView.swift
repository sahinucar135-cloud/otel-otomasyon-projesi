import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RoomListView()
                .tabItem { Label("Odalar", systemImage: "bed.double.fill") }

            CustomerListView()
                .tabItem { Label("Müşteriler", systemImage: "person.2.fill") }

            ReservationListView()
                .tabItem { Label("Rezervasyonlar", systemImage: "calendar") }
        }
    }
}

#Preview {
    ContentView()
}
