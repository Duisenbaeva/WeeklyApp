import SwiftUI

// MARK: - FullFeatureDemoView
// Combines ALL topics: RadialGradient, Stepper, DatePicker, @State/@Binding,
// Form patterns, animations, and clean refactored code.
// Covers: Week 10 - UI/UX Improvements, Code Refactoring, Full Integration

struct FullFeatureDemoView: View {

    // MARK: - @State
    @State private var model = BookingModel()
    @State private var currentStep: BookingStep = .details
    @State private var isAnimating: Bool = false

    // MARK: - Body
    var body: some View {
        ZStack {
            // Radial gradient background reacts to current step
            animatedBackground

            VStack(spacing: 0) {
                stepProgressBar
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Main step content with animated transitions
                Group {
                    switch currentStep {
                    case .details:  StepDetailsView(model: $model)
                    case .schedule: StepScheduleView(model: $model)
                    case .guests:   StepGuestsView(model: $model)
                    case .confirm:  StepConfirmView(model: model)
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))
                .id(currentStep)  // forces transition on step change

                Spacer()
                navigationButtons
                    .padding()
            }
        }
        .navigationTitle("Event Booking")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Background

    private var animatedBackground: some View {
        let colors = currentStep.gradientColors
        return ZStack {
            Color(.systemBackground).ignoresSafeArea()

            RadialGradient(
                colors: [colors[0].opacity(0.25), .clear],
                center: .topLeading,
                startRadius: 30,
                endRadius: 400
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [colors[1].opacity(0.18), .clear],
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 350
            )
            .ignoresSafeArea()
        }
        .animation(.easeInOut(duration: 0.6), value: currentStep)
    }

    // MARK: - Step Progress Bar

    private var stepProgressBar: some View {
        HStack(spacing: 0) {
            ForEach(BookingStep.allCases) { step in
                HStack(spacing: 0) {
                    stepDot(step: step)
                    if step != BookingStep.allCases.last {
                        Rectangle()
                            .fill(step.rawValue < currentStep.rawValue
                                  ? currentStep.gradientColors[0]
                                  : Color(.tertiarySystemBackground))
                            .frame(height: 3)
                    }
                }
            }
        }
        .padding(.vertical, 12)
    }

    private func stepDot(step: BookingStep) -> some View {
        let isCompleted = step.rawValue < currentStep.rawValue
        let isCurrent   = step == currentStep

        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isCurrent
                          ? currentStep.gradientColors[0]
                          : isCompleted ? Color.green : Color(.tertiarySystemBackground))
                    .frame(width: 32, height: 32)
                    .scaleEffect(isCurrent ? 1.15 : 1.0)
                    .animation(.spring(response: 0.35), value: currentStep)

                Image(systemName: isCompleted ? "checkmark" : step.icon)
                    .font(.caption.bold())
                    .foregroundStyle(isCurrent || isCompleted ? .white : .secondary)
            }
            Text(step.title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(isCurrent ? currentStep.gradientColors[0] : .secondary)
        }
    }

    // MARK: - Navigation Buttons

    private var navigationButtons: some View {
        HStack {
            if currentStep != .details {
                Button {
                    withAnimation(.spring(response: 0.4)) {
                        currentStep = currentStep.previous
                    }
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color(.secondarySystemBackground), in: Capsule())
                }
                .foregroundStyle(.primary)
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    if currentStep == .confirm {
                        // Final submit — could navigate away or show alert
                    } else {
                        currentStep = currentStep.next
                    }
                }
            } label: {
                Label(
                    currentStep == .confirm ? "Confirm Booking" : "Next",
                    systemImage: currentStep == .confirm ? "checkmark.circle.fill" : "chevron.right"
                )
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(currentStep.gradientColors[0], in: Capsule())
                .foregroundStyle(.white)
                .fontWeight(.semibold)
            }
        }
    }
}

// MARK: - Booking Model (clean data structure)

struct BookingModel {
    var eventName: String = ""
    var eventDate: Date = .now
    var duration: Int = 2          // hours
    var guestCount: Int = 10
    var isPremium: Bool = false
    var notes: String = ""
}

// MARK: - Booking Step Enum

enum BookingStep: Int, CaseIterable, Identifiable {
    case details = 0
    case schedule = 1
    case guests = 2
    case confirm = 3

    var id: Int { rawValue }
    var title: String { ["Details", "Schedule", "Guests", "Confirm"][rawValue] }
    var icon: String { ["pencil", "calendar", "person.2", "checkmark"][rawValue] }
    var gradientColors: [Color] {
        [[.purple, .indigo], [.teal, .blue], [.orange, .pink], [.green, .teal]][rawValue]
    }
    var next: BookingStep { BookingStep(rawValue: rawValue + 1) ?? .confirm }
    var previous: BookingStep { BookingStep(rawValue: rawValue - 1) ?? .details }
}

// MARK: - Step Subviews (refactored into separate structs)

struct StepDetailsView: View {
    @Binding var model: BookingModel
    var body: some View {
        VStack(spacing: 20) {
            stepTitle("Event Details", icon: "pencil.circle.fill", color: .purple)
            VStack(spacing: 14) {
                formField {
                    TextField("Event name (required)", text: $model.eventName)
                }
                formField {
                    Toggle("Premium Event ⭐", isOn: $model.isPremium)
                        .tint(.purple)
                }
                formField {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Notes").font(.caption).foregroundStyle(.secondary)
                        TextField("Optional notes...", text: $model.notes, axis: .vertical)
                            .lineLimit(3...5)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.top, 16)
    }
}

struct StepScheduleView: View {
    @Binding var model: BookingModel
    var body: some View {
        VStack(spacing: 20) {
            stepTitle("Schedule", icon: "calendar.circle.fill", color: .teal)
            VStack(spacing: 14) {
                formField {
                    DatePicker(
                        "Event Date & Time",
                        selection: $model.eventDate,
                        in: Date.now...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .tint(.teal)
                }
                formField {
                    Stepper(
                        "Duration: \(model.duration) hr\(model.duration == 1 ? "" : "s")",
                        value: $model.duration,
                        in: 1...12
                    )
                }
                infoRow(icon: "clock.fill", color: .teal,
                        text: "Ends at: \(endTime(from: model.eventDate, hours: model.duration))")
            }
            .padding(.horizontal)
        }
        .padding(.top, 16)
    }

    private func endTime(from date: Date, hours: Int) -> String {
        let end = Calendar.current.date(byAdding: .hour, value: hours, to: date) ?? date
        let f = DateFormatter(); f.timeStyle = .short
        return f.string(from: end)
    }
}

struct StepGuestsView: View {
    @Binding var model: BookingModel
    var body: some View {
        VStack(spacing: 20) {
            stepTitle("Guests", icon: "person.2.circle.fill", color: .orange)
            VStack(spacing: 14) {
                formField {
                    Stepper(value: $model.guestCount, in: 1...500, step: 5) {
                        HStack {
                            Text("Guests:")
                            Spacer()
                            Text("\(model.guestCount)")
                                .font(.title3.bold()).foregroundStyle(.orange)
                                .contentTransition(.numericText())
                                .animation(.snappy, value: model.guestCount)
                        }
                    }
                }

                // Animated guest icons
                LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 8)) {
                    ForEach(0..<min(model.guestCount, 40), id: \.self) { _ in
                        Image(systemName: "person.fill")
                            .foregroundStyle(.orange.opacity(0.8))
                            .font(.subheadline)
                            .transition(.scale.combined(with: .opacity))
                    }
                    if model.guestCount > 40 {
                        Text("+\(model.guestCount - 40)")
                            .font(.caption2.bold()).foregroundStyle(.secondary)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                .animation(.spring(response: 0.3), value: model.guestCount)
                .padding(.horizontal)

            }
            .padding(.horizontal)
        }
        .padding(.top, 16)
    }
}

struct StepConfirmView: View {
    let model: BookingModel
    private let df: DateFormatter = {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short; return f
    }()

    var body: some View {
        VStack(spacing: 20) {
            stepTitle("Confirm Booking", icon: "checkmark.circle.fill", color: .green)
            VStack(spacing: 2) {
                confirmRow("Event", model.eventName.isEmpty ? "(No name)" : model.eventName)
                confirmRow("Date", df.string(from: model.eventDate))
                confirmRow("Duration", "\(model.duration) hrs")
                confirmRow("Guests", "\(model.guestCount)")
                confirmRow("Premium", model.isPremium ? "Yes ⭐" : "No")
                if !model.notes.isEmpty {
                    confirmRow("Notes", model.notes)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal)
        }
        .padding(.top, 16)
    }

    private func confirmRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
        .padding(.vertical, 10)
        .padding(.horizontal)
        return Divider().padding(.horizontal)
    }
}

// MARK: - Shared Helpers (refactored reusables)

private func stepTitle(_ title: String, icon: String, color: Color) -> some View {
    HStack(spacing: 10) {
        Image(systemName: icon).font(.title2).foregroundStyle(color)
        Text(title).font(.title2.bold())
        Spacer()
    }
    .padding(.horizontal)
}

private func formField<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    content()
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
}

private func infoRow(icon: String, color: Color, text: String) -> some View {
    HStack(spacing: 10) {
        Image(systemName: icon).foregroundStyle(color)
        Text(text).font(.subheadline).foregroundStyle(.secondary)
        Spacer()
    }
    .padding()
    .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
}

#Preview {
    NavigationStack {
        FullFeatureDemoView()
    }
}
