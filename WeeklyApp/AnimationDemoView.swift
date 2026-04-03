import SwiftUI

// MARK: - AnimationDemoView
// Demonstrates various SwiftUI animation techniques.
// Covers: Week 10 - Animations (spring, easeInOut, withAnimation, transitions)

struct AnimationDemoView: View {

    // MARK: - State
    @State private var isExpanded: Bool = false
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 1.0
    @State private var isLoading: Bool = false
    @State private var loadingProgress: Double = 0
    @State private var bounceCount: Int = 0
    @State private var showCard: Bool = true

    // MARK: - Body
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Color.pink.opacity(0.12), Color(.systemBackground)],
                center: .bottomLeading,
                startRadius: 80,
                endRadius: 500
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    springAnimationCard
                    rotationAnimationCard
                    scaleAnimationCard
                    transitionCard
                    loadingAnimationCard
                    implicitAnimationCard
                }
                .padding()
            }
        }
        .navigationTitle("Animations")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Animation Cards

    // ── 1. Spring Animation ───────────────────────────────────────────────
    private var springAnimationCard: some View {
        animCard(title: "Spring Animation", icon: "waveform", color: .pink) {
            VStack(spacing: 16) {
                HStack(spacing: 0) {
                    ForEach(0..<5, id: \.self) { i in
                        Circle()
                            .fill(Color.pink.opacity(0.3 + Double(i) * 0.14))
                            .frame(width: 28, height: 28)
                            .offset(y: isExpanded ? -CGFloat(i) * 10 : 0)
                            // Staggered spring animations using delay
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.5)
                                .delay(Double(i) * 0.07),
                                value: isExpanded
                            )
                    }
                }

                Button("Spring: \(isExpanded ? "Collapse" : "Expand")") {
                    isExpanded.toggle()
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)

                Text(".spring(response: 0.5, dampingFraction: 0.5)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
    }

    // ── 2. Rotation Animation ─────────────────────────────────────────────
    private var rotationAnimationCard: some View {
        animCard(title: "Rotation", icon: "arrow.clockwise.circle", color: .orange) {
            VStack(spacing: 16) {
                Image(systemName: "gear.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.orange)
                    .rotationEffect(.degrees(rotation))   // driven by state
                    .animation(.linear(duration: 1.5), value: rotation)

                HStack(spacing: 12) {
                    Button("Rotate 90°") {
                        rotation += 90
                    }
                    Button("Rotate 360°") {
                        rotation += 360
                    }
                    Button("Reset") {
                        withAnimation(.spring()) { rotation = 0 }
                    }
                }
                .buttonStyle(.bordered)
                .tint(.orange)
            }
        }
    }

    // ── 3. Scale + Offset ─────────────────────────────────────────────────
    private var scaleAnimationCard: some View {
        animCard(title: "Scale & Offset", icon: "arrow.up.left.and.down.right.magnifyingglass", color: .teal) {
            VStack(spacing: 16) {
                Image(systemName: "star.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.teal)
                    .scaleEffect(scale)
                    .offset(x: offset)
                    .opacity(opacity)
                    .animation(.easeInOut(duration: 0.4), value: scale)
                    .animation(.spring(response: 0.4), value: offset)
                    .animation(.easeInOut(duration: 0.3), value: opacity)

                HStack(spacing: 10) {
                    Button("Scale Up") { scale = 1.8 }
                    Button("Slide") {
                        offset = offset == 0 ? 60 : 0
                    }
                    Button("Fade") { opacity = opacity == 1 ? 0.2 : 1.0 }
                    Button("Reset") {
                        scale = 1.0; offset = 0; opacity = 1.0
                    }
                }
                .buttonStyle(.bordered)
                .tint(.teal)
                .font(.caption)
            }
        }
    }

    // ── 4. Transition ─────────────────────────────────────────────────────
    private var transitionCard: some View {
        animCard(title: "Transitions", icon: "arrow.left.arrow.right.square", color: .purple) {
            VStack(spacing: 16) {
                if showCard {
                    HStack {
                        Image(systemName: "rectangle.fill.on.rectangle.fill")
                            .foregroundStyle(.purple)
                        Text("I slide + fade in/out!")
                            .font(.subheadline.bold())
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    // Asymmetric: slide in from top, slide out to bottom
                    .transition(.asymmetric(
                        insertion: .move(edge: .top).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
                }

                Button(showCard ? "Hide (slide out bottom)" : "Show (slide in top)") {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                        showCard.toggle()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)

                Text(".asymmetric(insertion: .move + .opacity, removal: .move + .opacity)")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // ── 5. Loading / Progress Animation ───────────────────────────────────
    private var loadingAnimationCard: some View {
        animCard(title: "Animated Progress", icon: "chart.bar.fill", color: .green) {
            VStack(spacing: 16) {
                // Progress bar with animated fill
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(.tertiarySystemBackground))
                            .frame(height: 16)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.green, .teal],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * loadingProgress, height: 16)
                            .animation(.spring(response: 0.5), value: loadingProgress)
                    }
                }
                .frame(height: 16)

                Text("\(Int(loadingProgress * 100))%")
                    .font(.title2.bold())
                    .foregroundStyle(.green)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: loadingProgress)

                HStack(spacing: 12) {
                    Button("Start") {
                        simulateLoading()
                    }
                    .disabled(isLoading)

                    Button("Reset") {
                        isLoading = false
                        withAnimation { loadingProgress = 0 }
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
        }
    }

    // Simulates incremental progress using Task + sleep
    private func simulateLoading() {
        isLoading = true
        Task {
            for i in 1...10 {
                try? await Task.sleep(nanoseconds: 200_000_000) // 0.2s
                await MainActor.run {
                    withAnimation { loadingProgress = Double(i) / 10.0 }
                }
            }
            await MainActor.run { isLoading = false }
        }
    }

    // ── 6. Implicit Animation ─────────────────────────────────────────────
    private var implicitAnimationCard: some View {
        animCard(title: "Implicit Animation (.animation)", icon: "bolt.fill", color: .yellow) {
            VStack(spacing: 14) {
                Text("Tap to bounce (\(bounceCount))")
                    .font(.headline)
                    .padding()
                    .background(Color.yellow.opacity(0.2), in: RoundedRectangle(cornerRadius: 12))
                    // Implicit animation: auto-animates whenever bounceCount changes
                    .scaleEffect(bounceCount % 2 == 1 ? 1.15 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.4), value: bounceCount)
                    .onTapGesture {
                        bounceCount += 1
                        // Bounce back after a delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            bounceCount += 1
                        }
                    }

                Text("Uses .animation(_, value:) — triggers when value changes, no withAnimation needed.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - Card Wrapper
    private func animCard<Content: View>(
        title: String,
        icon: String,
        color: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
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
        AnimationDemoView()
    }
}
