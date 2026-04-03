import SwiftUI

// MARK: - StateBindingView
// Demonstrates the @State / @Binding pattern for real-time UI updates.
// Covers: Week 9 - State Management

struct StateBindingView: View {

    // MARK: - @State (owned by this view)
    @State private var isToggled: Bool = false
    @State private var sliderValue: Double = 50
    @State private var username: String = ""
    @State private var selectedColor: Color = .blue

    let colors: [(String, Color)] = [
        ("Blue", .blue), ("Purple", .purple),
        ("Teal", .teal), ("Orange", .orange)
    ]

    // MARK: - Body
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [selectedColor.opacity(0.18), Color(.systemBackground)],
                center: .center,
                startRadius: 10,
                endRadius: 450
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: selectedColor)

            ScrollView {
                VStack(spacing: 24) {
                    conceptCard
                    toggleDemoCard
                    sliderDemoCard
                    textFieldDemoCard
                    colorPickerCard
                    // Pass @State down as @Binding to child view
                    childViewSection
                }
                .padding()
            }
        }
        .navigationTitle("@State & @Binding")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews

    private var conceptCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("How It Works", systemImage: "arrow.triangle.2.circlepath")
                .font(.headline)
            Text("@State stores a value owned by this view. When it changes, SwiftUI re-renders the body automatically. @Binding passes a reference to a child view so it can read and write the same value.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Toggle ────────────────────────────────────────────────────────────
    private var toggleDemoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Toggle with @State", systemImage: "switch.2")
                .font(.headline)
                .foregroundStyle(selectedColor)

            // Toggle binds directly to @State var isToggled
            Toggle("Enable Feature", isOn: $isToggled)
                .tint(selectedColor)

            // UI reacts to state change immediately
            HStack {
                Image(systemName: isToggled ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(isToggled ? .green : .red)
                Text(isToggled ? "Feature is ON" : "Feature is OFF")
                    .fontWeight(.medium)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                (isToggled ? Color.green : Color.red).opacity(0.1),
                in: RoundedRectangle(cornerRadius: 10)
            )
            .animation(.spring(response: 0.3), value: isToggled)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Slider ────────────────────────────────────────────────────────────
    private var sliderDemoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Slider with @State", systemImage: "slider.horizontal.3")
                .font(.headline)
                .foregroundStyle(selectedColor)

            Slider(value: $sliderValue, in: 0...100, step: 1)
                .tint(selectedColor)

            HStack {
                Text("Value:")
                    .foregroundStyle(.secondary)
                Text("\(Int(sliderValue))")
                    .font(.title2.bold())
                    .foregroundStyle(selectedColor)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: sliderValue)

                Spacer()

                // Visual bar proportional to value
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(.tertiarySystemBackground))
                        Capsule()
                            .fill(selectedColor)
                            .frame(width: geo.size.width * sliderValue / 100)
                    }
                }
                .frame(width: 100, height: 10)
                .animation(.spring(response: 0.2), value: sliderValue)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── TextField ─────────────────────────────────────────────────────────
    private var textFieldDemoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("TextField with @State", systemImage: "textfield")
                .font(.headline)
                .foregroundStyle(selectedColor)

            TextField("Enter your name...", text: $username)
                .textFieldStyle(.roundedBorder)

            if !username.isEmpty {
                Text("Hello, \(username)! 👋")
                    .font(.headline)
                    .foregroundStyle(selectedColor)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        .animation(.spring(response: 0.3), value: username.isEmpty)
    }

    // ── Color Picker ──────────────────────────────────────────────────────
    private var colorPickerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Accent Color (affects whole page)", systemImage: "paintpalette.fill")
                .font(.headline)

            HStack(spacing: 12) {
                ForEach(colors, id: \.0) { name, color in
                    Button {
                        withAnimation(.spring(response: 0.4)) {
                            selectedColor = color
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Circle()
                                .fill(color)
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Circle().stroke(
                                        selectedColor == color ? Color.primary : Color.clear,
                                        lineWidth: 2.5
                                    )
                                )
                                .scaleEffect(selectedColor == color ? 1.15 : 1.0)
                            Text(name).font(.caption2)
                        }
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.3), value: selectedColor)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Child View via @Binding ───────────────────────────────────────────
    private var childViewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("@Binding: Passing State to Child", systemImage: "arrow.down.to.line")
                .font(.headline)

            Text("The child view below reads & writes `isToggled` via @Binding — it does NOT own the value.")
                .font(.caption)
                .foregroundStyle(.secondary)

            // ChildToggleView receives a binding, not the state itself
            ChildToggleView(isOn: $isToggled, accentColor: selectedColor)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Child View demonstrating @Binding
// This view doesn't own `isOn` — it receives a Binding from its parent.
struct ChildToggleView: View {

    @Binding var isOn: Bool          // ← @Binding, not @State
    let accentColor: Color

    var body: some View {
        HStack {
            Image(systemName: "arrow.up.to.line")
                .foregroundStyle(.secondary)
            Text("Child View")
                .font(.subheadline.bold())
            Spacer()
            Button {
                withAnimation(.spring()) { isOn.toggle() }
            } label: {
                Label(
                    isOn ? "Turn OFF" : "Turn ON",
                    systemImage: isOn ? "power.circle.fill" : "power.circle"
                )
                .font(.subheadline)
                .foregroundStyle(accentColor)
            }
        }
        .padding()
        .background(accentColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        StateBindingView()
    }
}
