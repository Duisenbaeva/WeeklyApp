import SwiftUI

// MARK: - DatePickerDemoView
// Demonstrates DatePicker in multiple display styles.
// Covers: Week 9 - DatePicker Implementation + @State management

struct DatePickerDemoView: View {

    // MARK: - State
    @State private var selectedDate: Date = .now
    @State private var eventDate: Date = .now
    @State private var birthDate: Date = Calendar.current.date(
        byAdding: .year, value: -25, to: .now
    ) ?? .now
    @State private var reminderTime: Date = .now

    // Date range for birth date (no future dates)
    private var birthDateRange: PartialRangeThrough<Date> { ...Date.now }

    // MARK: - Formatters
    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .full
        return f
    }()

    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.timeStyle = .short
        return f
    }()

    // MARK: - Body
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Color.teal.opacity(0.15), Color(.systemBackground)],
                center: .topLeading,
                startRadius: 80,
                endRadius: 500
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    selectedDateBanner
                    graphicalPickerCard
                    compactPickerCard
                    timeOnlyPickerCard
                    birthDatePickerCard
                    codeNoteCard
                }
                .padding()
            }
        }
        .navigationTitle("DatePicker")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews

    /// Top banner showing currently selected date
    private var selectedDateBanner: some View {
        VStack(spacing: 4) {
            Text("Selected Date")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(dateFormatter.string(from: selectedDate))
                .font(.title3.bold())
                .foregroundStyle(.teal)
                .multilineTextAlignment(.center)
                .animation(.easeInOut, value: selectedDate)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── 1. Graphical DatePicker ───────────────────────────────────────────
    /// .graphical style shows a full calendar wheel
    private var graphicalPickerCard: some View {
        cardWrapper(title: "Graphical Style", icon: "calendar", color: .teal) {
            DatePicker(
                "Select Event Date",
                selection: $selectedDate,
                displayedComponents: .date   // date only, no time
            )
            .datePickerStyle(.graphical)
            .tint(.teal)
        }
    }

    // ── 2. Compact DatePicker ─────────────────────────────────────────────
    /// .compact shows a tappable label that expands inline
    private var compactPickerCard: some View {
        cardWrapper(title: "Compact Style", icon: "calendar.badge.clock", color: .indigo) {
            VStack(spacing: 12) {
                HStack {
                    Label("Event Date & Time", systemImage: "calendar")
                        .foregroundStyle(.secondary)
                    Spacer()
                    DatePicker(
                        "",
                        selection: $eventDate
                        // default displayedComponents = [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.compact)
                    .tint(.indigo)
                    .labelsHidden()
                }

                Text("Tap the date or time to edit")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // ── 3. Time Only Picker ───────────────────────────────────────────────
    /// displayedComponents: .hourAndMinute → time-only picker
    private var timeOnlyPickerCard: some View {
        cardWrapper(title: "Time Only", icon: "clock.fill", color: .orange) {
            HStack {
                Label("Reminder Time", systemImage: "bell.fill")
                    .foregroundStyle(.secondary)
                Spacer()
                DatePicker(
                    "",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute   // ← time only
                )
                .datePickerStyle(.compact)
                .tint(.orange)
                .labelsHidden()
            }
        }
    }

    // ── 4. Birth Date with Range ──────────────────────────────────────────
    /// Restricts selectable dates using a range (no future dates)
    private var birthDatePickerCard: some View {
        cardWrapper(title: "Date Range", icon: "person.fill", color: .pink) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Birth Date", systemImage: "gift.fill")
                        .foregroundStyle(.secondary)
                    Spacer()
                    DatePicker(
                        "",
                        selection: $birthDate,
                        in: birthDateRange,               // ← max date = today
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .tint(.pink)
                    .labelsHidden()
                }

                Text("Dates after today are disabled via `in: ...Date.now`")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // ── Style Reference Card ──────────────────────────────────────────────
    private var codeNoteCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("DisplayedComponents Options", systemImage: "doc.text.fill")
                .font(.headline)

            Divider()

            noteRow(".date", desc: "Date only (month/day/year)")
            noteRow(".hourAndMinute", desc: "Time only")
            noteRow("[.date, .hourAndMinute]", desc: "Both date and time")
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func noteRow(_ code: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(code)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.teal)
            Text("→ \(desc)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Reusable Card Wrapper
    private func cardWrapper<Content: View>(
        title: String,
        icon: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            content()
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    NavigationStack {
        DatePickerDemoView()
    }
}
