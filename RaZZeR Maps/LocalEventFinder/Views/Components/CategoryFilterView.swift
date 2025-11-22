import SwiftUI

struct CategoryFilterView: View {
    @Binding var selectedCategory: String?
    let categories: [String]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Button("All Categories") {
                    selectedCategory = nil
                    dismiss()
                }
                .foregroundColor(selectedCategory == nil ? AppTheme.primary : .primary)
                
                ForEach(categories, id: \.self) { category in
                    Button(category) {
                        selectedCategory = category
                        dismiss()
                    }
                    .foregroundColor(selectedCategory == category ? AppTheme.primary : .primary)
                }
            }
            .navigationTitle("Filter by Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CategoryFilterView(selectedCategory: .constant(nil), categories: ["Music", "Art", "Tech"]) 
}
