//
//  AddEditHorseView 2.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


//
//  AddEditHorseView.swift
//  HorseHQ
//
//  Swift 6 • iOS 17+
//

import SwiftUI
import SwiftData
import PhotosUI
#if canImport(UIKit)
import UIKit
#endif

@MainActor
struct AddEditHorseView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.magicTheme) private var T
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("ui.readability.highContrastCards") private var highContrastCards = false

    /// Pass a horse to edit; nil creates a new one.
    private let horseToEdit: Horse?

    // Form fields
    @State private var name: String = ""
    @State private var barnName: String = ""
    @State private var breed: String = ""
    @State private var sex: HorseSex = .unknown
    @State private var isFavorite = false
    @State private var hasDOB: Bool = false
    @State private var dob: Date = .now
    @State private var notes: String = ""

    // Photo
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    init(horse: Horse? = nil) {
        self.horseToEdit = horse
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section {
                        GlassCard(padding: 14) {
                            headerCard
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section {
                        GlassCard(padding: 14) {
                            VStack(spacing: 12) {
                                readableTextField("Name", text: $name)
                                readableTextField("Barn name (optional)", text: $barnName)
                                readableTextField("Breed (optional)", text: $breed)

                                Toggle("Favorite horse", isOn: $isFavorite)
                                    .tint(T.accent)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(primaryTextColor)

                                HStack(spacing: 12) {
                                    Text("Sex")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(primaryTextColor)
                                    Spacer()
                                    Picker("Sex", selection: $sex) {
                                        ForEach(HorseSex.allCases) { s in
                                            Text(s.rawValue.capitalized).tag(s)
                                        }
                                    }
                                    .labelsHidden()
                                    .pickerStyle(.menu)
                                    .tint(T.accent)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(inputFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                Toggle("Date of birth", isOn: $hasDOB)
                                    .tint(T.accent)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(primaryTextColor)
                                if hasDOB {
                                    DatePicker("DOB", selection: $dob, displayedComponents: .date)
                                        .datePickerStyle(.compact)
                                        .tint(T.accent)
                                        .foregroundStyle(primaryTextColor)
                                }
                            }
                        }
                    }
                    header: {
                        sectionHeader("Basics")
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section {
                        GlassCard(padding: 14) {
                            TextEditor(text: $notes)
                                .scrollContentBackground(.hidden)
                                .foregroundStyle(.primary)
                                .frame(minHeight: 160)
                                .padding(10)
                                .background(inputFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    header: {
                        sectionHeader("Notes")
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .magicalListStyle()
                .navigationTitle(horseToEdit == nil ? "Add Horse" : "Edit Horse")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { dismiss() } label: {
                            Text("Cancel")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(primaryTextColor)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(inputFill, in: Capsule())
                                .overlay(
                                    Capsule()
                                        .strokeBorder(inputStroke, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { save() } label: {
                            Text("Save")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(saveTextColor)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(saveFill, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(name.trimmed.isEmpty)
                        .opacity(name.trimmed.isEmpty ? 0.58 : 1)
                    }
                }
                .onAppear { loadIfEditing() }
                .onChange(of: photoItem) { _, newItem in
                    guard let newItem else { return }
                    Task { await loadPhoto(from: newItem) }
                }
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(inputFill)

                HStack(spacing: 14) {
                    avatar
                    VStack(alignment: .leading, spacing: 4) {
                        Text(name.trimmed.isEmpty ? "New horse" : name.trimmed)
                            .font(.title3.weight(.semibold))

                        let meta = [barnName.trimmed, breed.trimmed]
                            .filter { !$0.isEmpty }
                            .joined(separator: " • ")

                        if !meta.isEmpty {
                            Text(meta)
                                .foregroundStyle(secondaryTextColor)
                                .font(.subheadline)
                        } else {
                            Text("Tap to add details")
                                .foregroundStyle(secondaryTextColor)
                                .font(.subheadline)
                        }
                    }

                    Spacer()
                }
                .padding(14)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(inputStroke, lineWidth: 1)
            )

            HStack(spacing: 10) {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Choose Photo", systemImage: "photo")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(T.accent)

                    if photoData != nil {
                        Button(role: .destructive) {
                        photoData = nil
                        photoItem = nil
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                }

                Spacer()
            }
        }
    }

    private var avatar: some View {
        Group {
            if let photoData, let ui = UIImage(data: photoData) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(inputFill)
                    Text(String(name.trimmed.prefix(1)).uppercased().isEmpty ? "H" : String(name.trimmed.prefix(1)).uppercased())
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(primaryTextColor)
                }
            }
        }
        .frame(width: 64, height: 64)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(inputStroke, lineWidth: 1)
        )
    }

    private var inputFill: some ShapeStyle {
        if colorScheme == .dark {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [
                        T.bgTop.opacity(highContrastCards ? 0.72 : 0.56),
                        T.bgBottom.opacity(highContrastCards ? 0.76 : 0.58)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        return AnyShapeStyle(
            LinearGradient(
                colors: [
                    Color.white.opacity(highContrastCards ? 0.98 : 0.92),
                    T.accent.opacity(highContrastCards ? 0.20 : 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var inputStroke: Color {
        if highContrastCards {
            return T.accent.opacity(colorScheme == .dark ? 0.68 : 0.54)
        }
        return T.glow.opacity(colorScheme == .dark ? 0.48 : 0.38)
    }

    private var primaryTextColor: Color {
        colorScheme == .dark
        ? Color.white.opacity(highContrastCards ? 0.98 : 0.94)
        : Color.black.opacity(highContrastCards ? 0.96 : 0.90)
    }

    private var secondaryTextColor: Color {
        colorScheme == .dark
        ? Color.white.opacity(highContrastCards ? 0.85 : 0.72)
        : Color.black.opacity(highContrastCards ? 0.74 : 0.58)
    }

    private var placeholderTextColor: Color {
        colorScheme == .dark
        ? Color.white.opacity(highContrastCards ? 0.64 : 0.54)
        : Color.black.opacity(highContrastCards ? 0.56 : 0.42)
    }

    private var saveFill: some ShapeStyle {
        if name.trimmed.isEmpty {
            return AnyShapeStyle(Color.gray.opacity(colorScheme == .dark ? 0.35 : 0.45))
        }
        return AnyShapeStyle(
            LinearGradient(
                colors: [T.accent, T.glow],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    private var saveTextColor: Color {
        #if canImport(UIKit)
        let ui = UIColor(T.accent)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        if ui.getRed(&r, green: &g, blue: &b, alpha: &a) {
            let luminance = (0.299 * r) + (0.587 * g) + (0.114 * b)
            return luminance > 0.65 ? .black : .white
        }
        #endif
        return .white
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.headline.weight(.semibold))
            .foregroundStyle(primaryTextColor)
            .textCase(nil)
            .padding(.top, 4)
    }

    private func readableTextField(_ title: String, text: Binding<String>) -> some View {
        TextField(
            "",
            text: text,
            prompt: Text(title).foregroundStyle(placeholderTextColor)
        )
        .textInputAutocapitalization(.words)
        .autocorrectionDisabled()
        .foregroundStyle(primaryTextColor)
        .font(.body.weight(.medium))
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(inputFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(inputStroke.opacity(0.65), lineWidth: 1)
        )
    }

    // MARK: - Data

    private func loadIfEditing() {
        guard let h = horseToEdit else { return }
        name = h.name
        barnName = h.barnName
        breed = h.breed
        sex = h.sex
        isFavorite = h.isFavorite
        if let d = h.dob {
            hasDOB = true
            dob = d
        } else {
            hasDOB = false
            dob = .now
        }
        notes = h.notes
        photoData = h.photoData
    }

    private func save() {
        let finalName = name.trimmed
        guard !finalName.isEmpty else { return }

        if let h = horseToEdit {
            h.name = finalName
            h.barnName = barnName.trimmed
            h.breed = breed.trimmed
            h.sex = sex
            h.isFavorite = isFavorite
            h.dob = hasDOB ? dob : nil
            h.notes = notes
            h.photoData = photoData
        } else {
            let h = Horse(
                name: finalName,
                barnName: barnName.trimmed,
                breed: breed.trimmed,
                sex: sex,
                isFavorite: isFavorite,
                dob: hasDOB ? dob : nil,
                notes: notes,
                photoData: photoData
            )
            modelContext.insert(h)
        }

        // subtle haptic
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif

        dismiss()
    }

    private func loadPhoto(from item: PhotosPickerItem) async {
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                await MainActor.run { self.photoData = data }
            }
        } catch {
            // Non-fatal; ignore silently for now (you can add a toast later)
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
