import SwiftUI

struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var app: AppViewModel
    @State private var username: String = ""
    @State private var isUsernameValid = true
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Profile Settings")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Username")
                            .font(.headline.weight(.semibold))
                            .foregroundColor(.white)
                        
                        TextField("Enter username", text: $username)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onChange(of: username) { newValue in
                                validateUsername(newValue)
                            }
                        
                        if !isUsernameValid, let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        Text("3-15 characters, letters and numbers only")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(spacing: 12) {
                    Button("Save Changes") {
                        saveProfile()
                    }
                    .disabled(!isUsernameValid || username.isEmpty)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear {
            username = app.profile.username
        }
        .tint(.white)
    }
    
    private func validateUsername(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty {
            isUsernameValid = false
            errorMessage = "Username cannot be empty"
            return
        }
        
        if trimmed.count < 3 {
            isUsernameValid = false
            errorMessage = "Username must be at least 3 characters"
            return
        }
        
        if trimmed.count > 15 {
            isUsernameValid = false
            errorMessage = "Username must be 15 characters or less"
            return
        }
        
        let allowedCharacters = CharacterSet.alphanumerics
        if trimmed.rangeOfCharacter(from: allowedCharacters.inverted) != nil {
            isUsernameValid = false
            errorMessage = "Username can only contain letters and numbers"
            return
        }
        
        isUsernameValid = true
        errorMessage = nil
    }
    
    private func saveProfile() {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        app.updateUsername(trimmedUsername)
        dismiss()
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AppViewModel())
}
