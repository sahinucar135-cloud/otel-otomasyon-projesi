import SwiftUI

struct CustomerListView: View {
    @State private var customers: [Customer] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingCreate = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(customers) { customer in
                    NavigationLink(value: customer) {
                        VStack(alignment: .leading) {
                            Text(customer.fullName).font(.headline)
                            Text(customer.email).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteCustomer)
            }
            .navigationTitle("Müşteriler")
            .navigationDestination(for: Customer.self) { customer in
                CustomerFormView(existingCustomer: customer) { await loadCustomers() }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingCreate = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingCreate) {
                NavigationStack {
                    CustomerFormView(existingCustomer: nil) { await loadCustomers() }
                }
            }
            .task { await loadCustomers() }
            .refreshable { await loadCustomers() }
            .overlay { if isLoading { ProgressView() } }
            .alert("Hata", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func loadCustomers() async {
        isLoading = true
        defer { isLoading = false }
        do {
            customers = try await APIService.shared.fetchCustomers()
        } catch {
            errorMessage = "Müşteriler yüklenemedi: \(error.localizedDescription)"
        }
    }

    private func deleteCustomer(at offsets: IndexSet) {
        for index in offsets {
            let customer = customers[index]
            Task {
                try? await APIService.shared.deleteCustomer(id: customer.id)
                await loadCustomers()
            }
        }
    }
}

extension Customer: Hashable {
    static func == (lhs: Customer, rhs: Customer) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

#Preview {
    CustomerListView()
}
