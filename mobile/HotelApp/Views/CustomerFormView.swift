import SwiftUI

struct CustomerFormView: View {
    var existingCustomer: Customer?
    var onSaved: () async -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var address: String = ""
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Müşteri Bilgileri") {
                TextField("Ad Soyad", text: $fullName)
                TextField("E-posta", text: $email)
                    .keyboardType(.emailAddress)
                TextField("Telefon", text: $phone)
                    .keyboardType(.phonePad)
                TextField("Adres", text: $address)
            }

            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            }
        }
        .navigationTitle(existingCustomer == nil ? "Yeni Müşteri" : "Müşteriyi Düzenle")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Kaydet") { Task { await save() } }
            }
        }
        .onAppear {
            if let customer = existingCustomer {
                fullName = customer.fullName
                email = customer.email
                phone = customer.phone
                address = customer.address ?? ""
            }
        }
    }

    private func save() async {
        let payload = CustomerPayload(fullName: fullName, email: email, phone: phone, address: address)
        do {
            if let customer = existingCustomer {
                _ = try await APIService.shared.updateCustomer(id: customer.id, payload)
            } else {
                _ = try await APIService.shared.createCustomer(payload)
            }
            await onSaved()
            dismiss()
        } catch {
            errorMessage = "Kaydedilemedi: \(error.localizedDescription)"
        }
    }
}

#Preview {
    NavigationStack { CustomerFormView(existingCustomer: nil) { } }
}
