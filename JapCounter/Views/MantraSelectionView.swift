import SwiftUI

/// Mantra / Prayer selection supporting built-in mantras, custom add/edit/delete,
/// and per-mantra saved counting histories without ever losing progress.
public struct MantraSelectionView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    public var isPresentedModally: Bool

    @State private var showAddEditSheet = false
    @State private var editingMantra: Mantra? = nil
    @State private var mantraToDelete: Mantra? = nil

    public init(isPresentedModally: Bool = false) {
        self.isPresentedModally = isPresentedModally
    }

    public var body: some View {
        ZStack {
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(manager.mantras) { mantra in
                        let isSelected = mantra.id == manager.selectedMantra.id
                        let progress = manager.engine.snapshot.progressByMantra[mantra.id]
                        let totalReps = manager.engine.repetitions(for: mantra.id)
                        let rounds = manager.engine.completedRounds(for: mantra.id)

                        Button {
                            manager.selectMantra(mantra)
                            if isPresentedModally {
                                dismiss()
                            }
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            isSelected
                                                ? AnyShapeStyle(JapTheme.pillSelectedGradient)
                                                : AnyShapeStyle(JapTheme.subtleFill(scheme))
                                        )
                                        .frame(width: 44, height: 44)
                                    LotusGlyph(
                                        size: 24,
                                        glowing: isSelected,
                                        color: isSelected ? .white : JapTheme.lavender
                                    )
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(mantra.name)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(JapTheme.primaryText(scheme))
                                        if isSelected {
                                            Text("Active")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 2)
                                                .background(Capsule().fill(JapTheme.primaryPurple))
                                        }
                                    }

                                    if let script = mantra.displayScript {
                                        Text(script)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundStyle(JapTheme.lavender.opacity(scheme == .dark ? 0.88 : 0.95))
                                            .lineLimit(1)
                                    }

                                    if !mantra.subtitle.isEmpty {
                                        Text(mantra.subtitle)
                                            .font(.system(size: 12))
                                            .foregroundStyle(JapTheme.secondaryText(scheme))
                                            .lineLimit(1)
                                    }

                                    HStack(spacing: 10) {
                                        if let progress, progress.currentCount > 0 {
                                            Text("In progress: \(progress.currentCount)/\(progress.targetCount)")
                                                .foregroundStyle(JapTheme.lavender)
                                        }
                                        Text("\(totalReps) total · \(rounds) \(rounds == 1 ? "round" : "rounds")")
                                            .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.85))
                                    }
                                    .font(.system(size: 11, weight: .medium))
                                }

                                Spacer()

                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundStyle(JapTheme.brightPurple)
                                }
                            }
                            .padding(14)
                            .japGlassCard(cornerRadius: 18, borderOpacity: isSelected ? 0.55 : 0.14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(isSelected ? JapTheme.brightPurple.opacity(0.75) : .clear, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                editingMantra = mantra
                                showAddEditSheet = true
                            } label: {
                                Label("Edit Name", systemImage: "pencil")
                            }
                            if mantra.isCustom && manager.mantras.count > 1 {
                                Button(role: .destructive) {
                                    mantraToDelete = mantra
                                } label: {
                                    Label("Delete Mantra", systemImage: "trash")
                                }
                            }
                        }
                    }

                    Button {
                        editingMantra = nil
                        showAddEditSheet = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 18))
                            Text("Add Custom Mantra")
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundStyle(JapTheme.lavender)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(JapTheme.primaryPurple.opacity(0.55), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .padding(.top, 6)

                    Text("Tip: Press and hold any mantra to rename it or remove custom mantras. Switching mantras safely preserves each mantra's progress.")
                        .font(.system(size: 12))
                        .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                        .padding(.top, 6)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle("Mantra / Prayer")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: isPresentedModally ? "xmark" : "chevron.left")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(JapTheme.lavender)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editingMantra = nil
                    showAddEditSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
        .sheet(isPresented: $showAddEditSheet) {
            AddEditMantraSheet(existing: editingMantra) { name, subtitle, scriptText in
                if let existing = editingMantra {
                    manager.updateMantra(id: existing.id, name: name, subtitle: subtitle, scriptText: scriptText)
                } else {
                    manager.addCustomMantra(name: name, subtitle: subtitle, scriptText: scriptText, selectImmediately: true)
                }
            }
        }
        .alert("Delete Mantra?", isPresented: Binding(
            get: { mantraToDelete != nil },
            set: { if !$0 { mantraToDelete = nil } }
        )) {
            Button("Delete", role: .destructive) {
                if let target = mantraToDelete {
                    manager.deleteCustomMantra(id: target.id)
                }
                mantraToDelete = nil
            }
            Button("Cancel", role: .cancel) { mantraToDelete = nil }
        } message: {
            Text("This removes the custom mantra from your list. Past session records remain safely counted in your lifetime totals.")
        }
    }
}

private struct AddEditMantraSheet: View {
    let existing: Mantra?
    let onSave: (String, String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var name: String = ""
    @State private var subtitle: String = ""
    @State private var scriptText: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                JapTheme.screenBackgroundGradient(scheme).ignoresSafeArea()

                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mantra Name")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JapTheme.secondaryText(scheme))
                        TextField("e.g., Om Mani Padme Hum", text: $name)
                            .font(.system(size: 16, weight: .medium))
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(JapTheme.subtleFill(scheme)))
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Mantra Script (Optional)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JapTheme.secondaryText(scheme))
                        TextField("e.g., ॐ मणि पद्मे हूँ", text: $scriptText)
                            .font(.system(size: 15))
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(JapTheme.subtleFill(scheme)))
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Meaning or Subtitle (Optional)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JapTheme.secondaryText(scheme))
                        TextField("e.g., Compassion & Inner Peace", text: $subtitle)
                            .font(.system(size: 15))
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(JapTheme.subtleFill(scheme)))
                    }

                    Spacer()

                    PrimaryGradientButton(
                        title: existing == nil ? "Add Mantra" : "Save Changes",
                        isEnabled: !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ) {
                        onSave(name, subtitle, scriptText)
                        dismiss()
                    }
                }
                .padding(20)
            }
            .navigationTitle(existing == nil ? "New Mantra" : "Edit Mantra")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
        .onAppear {
            if let existing {
                name = existing.name
                subtitle = existing.subtitle
                scriptText = existing.scriptText ?? ""
            }
        }
    }
}
