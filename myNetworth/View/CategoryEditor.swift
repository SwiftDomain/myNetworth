//
//  CategoryEditor.swift
//  myNetworth
//

import SwiftUI

/// Adds a custom category, or changes one.
struct CategoryEditor: View {
    var viewModel: NetWorthViewModel
    /// The category to change, or nil for a new one.
    private let category: CustomCategory?
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isNameFocused: Bool
    @State private var name: String
    @State private var itemType: ItemType
    @State private var color: Color

    private static let boxWidth: CGFloat = 190

    init(viewModel: NetWorthViewModel, category: CustomCategory? = nil) {
        self.viewModel = viewModel
        self.category = category
        _name = State(initialValue: category?.name ?? "")
        _itemType = State(initialValue: category.flatMap { ItemType(rawValue: $0.itemType) } ?? .asset)
        _color = State(initialValue: category.flatMap { Color(hex: $0.colorHex) } ?? .gray)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// How many accounts use the category, counting one that's in several years once.
    private var itemCount: Int {
        category.map { Set(viewModel.items(in: $0).map(\.name)).count } ?? 0
    }

    var body: some View {
        let takenName = viewModel.existingCategoryName(matching: name, type: itemType, excluding: category)
        let itemCount = itemCount

        NavigationStack {
            Form {
                Section {
                    FieldBoxRow(title: "Name", isFocused: isNameFocused, hasError: takenName != nil, width: Self.boxWidth) {
                        TextField("Name", text: $name, prompt: Text("Name"))
                            .focused($isNameFocused)
                            .submitLabel(.done)
                            .accessibilityLabel("Name")
                    }
                    .onTapGesture { isNameFocused = true }

                    if let takenName {
                        Label("You already have a category called \(takenName)", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .listRowBackground(Theme.errorBackground)
                    }

                    if itemCount > 0 {
                        LabeledContent("Type", value: typeName(itemType))
                    } else {
                        FieldBoxRow(title: "Type", width: Self.boxWidth) {
                            Picker("Type", selection: $itemType) {
                                Text(typeName(.asset)).tag(ItemType.asset)
                                Text(typeName(.liability)).tag(ItemType.liability)
                            }
                            .labelsHidden()
                            // The default gray looks read-only.
                            .tint(.primary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }

                    FieldBoxRow(title: "Color", width: Self.boxWidth) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(color)
                            .frame(height: 24)
                            .accessibilityHidden(true)
                        ColorPicker("Color", selection: $color, supportsOpacity: false)
                            .labelsHidden()
                    }
                } footer: {
                    if category != nil {
                        if itemCount == 0 {
                            Text("No items use this category yet.")
                        } else {
                            Text("Used by \(itemCount) \(itemCount == 1 ? "item" : "items"). A new name updates every item that uses it, in every year. The type can't change while items use it.")
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(category == nil ? "New Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty || takenName != nil)
                }
            }
        }
    }

    private func typeName(_ type: ItemType) -> String {
        type == .asset ? String(localized: "Asset") : String(localized: "Liability")
    }

    private func save() {
        let colorHex = color.toHex() ?? "#808080"
        if let category {
            viewModel.updateCustomCategory(category, name: trimmedName, itemType: itemType, colorHex: colorHex)
        } else {
            viewModel.addCustomCategory(CustomCategory(name: trimmedName, itemType: itemType.rawValue, colorHex: colorHex))
        }
        dismiss()
    }
}
