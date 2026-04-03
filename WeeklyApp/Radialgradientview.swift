import SwiftUI

// MARK: - RadialGradientView
// Demonstrates custom background design using RadialGradient.
// Covers: Week 9 - Radial Gradient UI

struct RadialGradientView: View {

    // MARK: State
    @State private var selectedPalette: Int = 0

    // Color palettes to cycle through
    let palettes: [[Color]] = [
        [.purple, .indigo, .black],
        [.orange, .pink, .red],
        [.teal, .green, .blue],
        [.yellow, .orange, .pink]
    ]

    let paletteNames = ["Cosmic", "Sunset", "Ocean", "Dawn"]

    // MARK: Body
    var body: some View {
        ZStack {
            // ── Background: layered radial gradients ──────────────────────
            backgroundLayer

            // ── Content ───────────────────────────────────────────────────
            VStack(spacing: 32) {
                headerSection
                palettePickerSection
                infoCard
            }
            .padding()
        }
        .navigationTitle("Radial Gradient UI")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews

    /// Layered RadialGradient background
    private var backgroundLayer: some View {
        ZStack {
            // Base dark background
            Color.black.ignoresSafeArea()

            // Primary large radial gradient (top-left glow)
            RadialGradient(
                colors: [
                    palettes[selectedPalette][0].opacity(0.7),
                    .clear
                ],
                center: .topLeading,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()

            // Secondary radial gradient (bottom-right glow)
            RadialGradient(
                colors: [
                    palettes[selectedPalette][1].opacity(0.5),
                    .clear
                ],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 350
            )
            .ignoresSafeArea()

            // Center subtle radial for depth
            RadialGradient(
                colors: [
                    palettes[selectedPalette][2].opacity(0.2),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 200
            )
            .ignoresSafeArea()
        }
        // Animate smoothly when palette changes
        .animation(.easeInOut(duration: 0.6), value: selectedPalette)
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("RadialGradient")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("Layered gradients create depth and atmosphere")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 20)
    }

    private var palettePickerSection: some View {
        VStack(spacing: 12) {
            Text("Choose a Palette")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            // Horizontal palette selector
            HStack(spacing: 16) {
                ForEach(0..<palettes.count, id: \.self) { index in
                    paletteButton(index: index)
                }
            }
        }
    }

    private func paletteButton(index: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                selectedPalette = index
            }
        } label: {
            VStack(spacing: 6) {
                // Color swatch using a small radial gradient preview
                Circle()
                    .fill(
                        RadialGradient(
                            colors: palettes[index],
                            center: .topLeading,
                            startRadius: 2,
                            endRadius: 30
                        )
                    )
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                selectedPalette == index ? Color.white : Color.clear,
                                lineWidth: 2.5
                            )
                    )
                    .shadow(color: palettes[index][0].opacity(0.6), radius: 8)
                    .scaleEffect(selectedPalette == index ? 1.15 : 1.0)

                Text(paletteNames[index])
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35), value: selectedPalette)
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("How RadialGradient Works", systemImage: "info.circle.fill")
                .font(.headline)
                .foregroundStyle(.white)

            Divider().background(.white.opacity(0.3))

            infoRow(icon: "1.circle", text: "Define colors array (inner → outer)")
            infoRow(icon: "2.circle", text: "Set center point (e.g. .topLeading)")
            infoRow(icon: "3.circle", text: "Control startRadius & endRadius")
            infoRow(icon: "4.circle", text: "Layer multiple gradients with ZStack")
        }
        .padding(20)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private func infoRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(palettes[selectedPalette][0])
                .font(.system(size: 18, weight: .semibold))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
        }
    }
}

#Preview {
    NavigationStack {
        RadialGradientView()
    }
}
