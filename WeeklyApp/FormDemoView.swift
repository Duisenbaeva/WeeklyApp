import SwiftUI

// MARK: - FormDemoView
// Builds a complete form combining Stepper and DatePicker.
// Covers: Week 10 - Form Handling, UI/UX Improvements, Code Refactoring

struct FormDemoView: View {

    // MARK: - State
    @State private var eventName: String = ""
    @State private var guestCount: Int = 2
    @State private var eventDate: Date = .now
    @State private var reminderDaysBefore: Int = 1
    @State private var isPremium: Bool = false
    @State private var selectedCategory: EventCategory = .birthday
    @State private var isSubmitted: Bool = false
    @State private var showConfirmation: Bool = false

    // MARK: - Enums
    enum EventCategory: String, CaseIterable, Identifiable {
        case birthday = "🎂 Birthday"
        case meeting = "💼 Meeting"
        case party = "🎉 Party"
        case travel = "✈️ Travel"
        var id: Self { self }
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Color.purple.opacity(0.12), Color(.systemBackground)],
                center: .topTrailing,
                startRadius: 60,
                endRadius: 500
            )
            .ignoresSafeArea()

            // SwiftUI Form for grouped input sections
            Form {
                eventDetailsSection
                schedulingSection
                guestsSection
                optionsSection
                submitSection
            }
            .scrollContentBackground(.hidden) // transparent so gradient shows

            // Confirmation overlay
            if showConfirmation {
                confirmationOverlay
            }
        }
        .navigationTitle("Event Form")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Form Sections

    // ── 1. Event Details ──────────────────────────────────────────────────
    private var eventDetailsSection: some View {
        Section {
            // Text field for event name
            HStack {
                Image(systemName: "pencil.circle.fill")
                    .foregroundStyle(.purple)
                TextField("Event name", text: $eventName)
            }

            // Picker for category (segmented style inside Form)
            Picker("Category", selection: $selectedCategory) {
                ForEach(EventCategory.allCases) { cat in
                    Text(cat.rawValue).tag(cat)
                }
            }
            .pickerStyle(.menu)

        } header: {
            Label("Event Details", systemImage: "calendar.badge.plus")
        }
    }

    // ── 2. Scheduling ─────────────────────────────────────────────────────
    private var schedulingSection: some View {
        Section {
            // DatePicker inside Form row
            DatePicker(
                "Event Date",
                selection: $eventDate,
                in: Date.now...,               // future dates only
                displayedComponents: [.date, .hourAndMinute]
            )
            .datePickerStyle(.compact)
            .tint(.purple)

            // Stepper for reminder days
            Stepper(
                "Reminder: \(reminderDaysBefore) day\(reminderDaysBefore == 1 ? "" : "s") before",
                value: $reminderDaysBefore,
                in: 0...30
            )

        } header: {
            Label("Scheduling", systemImage: "clock.fill")
        } footer: {
            Text("You'll be reminded \(reminderDaysBefore) day(s) before the event.")
                .font(.caption)
        }
    }

    // ── 3. Guests ─────────────────────────────────────────────────────────
    private var guestsSection: some View {
        Section {
            // Stepper for guest count with custom label
            Stepper(value: $guestCount, in: 1...100) {
                HStack {
                    Image(systemName: "person.2.fill")
                        .foregroundStyle(.purple)
                    Text("Guests:")
                    Spacer()
                    Text("\(guestCount)")
                        .font(.title3.bold())
                        .foregroundStyle(.purple)
                        .contentTransition(.numericText())
                        .animation(.snappy, value: guestCount)
                }
            }

            // Visually show first 10 guest slots
            if guestCount > 0 {
                LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 10)) {
                    ForEach(0..<min(guestCount, 30), id: \.self) { _ in
                        Image(systemName: "person.fill")
                            .foregroundStyle(.purple.opacity(0.7))
                            .font(.caption)
                    }
                    if guestCount > 30 {
                        Text("+\(guestCount - 30)")
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)
                    }
                }
                .animation(.spring(response: 0.3), value: guestCount)
            }

        } header: {
            Label("Guest List", systemImage: "person.3.fill")
        }
    }

    // ── 4. Options ────────────────────────────────────────────────────────
    private var optionsSection: some View {
        Section {
            Toggle(isOn: $isPremium) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    Text("Premium Event")
                }
            }
            .tint(.purple)

            if isPremium {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    Text("Priority support & featured listing included.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }

        } header: {
            Label("Options", systemImage: "gearshape.fill")
        }
    }

    // ── 5. Submit ─────────────────────────────────────────────────────────
    private var submitSection: some View {
        Section {
            // Validation: name must not be empty
            Button {
                withAnimation(.spring(response: 0.4)) {
                    isSubmitted = true
                    showConfirmation = true
                }
            } label: {
                HStack {
                    Spacer()
                    Label("Submit Event", systemImage: "paperplane.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(
                RoundedRectangle(cornerRadius: 10)
                    .fill(eventName.isEmpty ? Color.gray : Color.purple)
                    .padding(.vertical, 4)
            )
            .disabled(eventName.isEmpty)

            if eventName.isEmpty {
                Text("⚠️ Please enter an event name to continue.")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }

    // MARK: - Confirmation Overlay
    private var confirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                    .scaleEffect(showConfirmation ? 1.0 : 0.3)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showConfirmation)

                Text("Event Created!")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                VStack(alignment: .leading, spacing: 8) {
                    confirmRow(label: "Name", value: eventName)
                    confirmRow(label: "Category", value: selectedCategory.rawValue)
                    confirmRow(label: "Guests", value: "\(guestCount)")
                    confirmRow(label: "Reminder", value: "\(reminderDaysBefore) day(s) before")
                    confirmRow(label: "Premium", value: isPremium ? "Yes ⭐" : "No")
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

                Button("Close") {
                    withAnimation(.spring()) { showConfirmation = false }
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)
            }
            .padding(28)
        }
        .transition(.opacity.combined(with: .scale))
    }

    private func confirmRow(label: String, value: String) -> some View {
        HStack {
            Text(label + ":").foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold).foregroundStyle(.white)
        }
    }
}

#Preview {
    NavigationStack {
        FormDemoView()
    }
}
