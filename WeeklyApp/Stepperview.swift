import SwiftUI

// MARK: - StepperDemoView
// Demonstrates Stepper component for incremental user input.
// Covers: Week 9 - Stepper Integration + @State management

struct StepperDemoView: View {

    // MARK: - State Variables
    @State private var quantity: Int = 1
    @State private var fontSize: Double = 16
    @State private var rating: Int = 3

    // Constants
    private let quantityRange = 1...20
    private let fontRange: ClosedRange<Double> = 10...36
    private let ratingRange = 1...5

    // MARK: - Body
    var body: some View {
        ZStack {
            // Subtle radial gradient background
            RadialGradient(
                colors: [Color.indigo.opacity(0.15), Color(.systemBackground)],
                center: .topTrailing,
                startRadius: 50,
                endRadius: 500
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    headerCard
                    quantityStepperCard
                    fontSizeStepperCard
                    ratingStepperCard
                    summaryCard
                }
                .padding()
            }
        }
        .navigationTitle("Stepper Integration")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Subviews

    private var headerCard: some View {
        HStack {
            Image(systemName: "plus.forwardslash.minus")
                .font(.system(size: 36))
                .foregroundStyle(.indigo)
            VStack(alignment: .leading) {
                Text("Stepper Component")
                    .font(.title2.bold())
                Text("Incremental user input control")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Quantity Stepper ──────────────────────────────────────────────────
    private var quantityStepperCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Product Quantity", systemImage: "cart.fill")
                .font(.headline)
                .foregroundStyle(.indigo)

            // The Stepper binds to @State var quantity
            Stepper(
                "Quantity: \(quantity)",
                value: $quantity,
                in: quantityRange
            )
            .padding()
            .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

            // Visual indicator: repeat item icon by quantity
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(0..<quantity, id: \.self) { _ in
                        Image(systemName: "shippingbox.fill")
                            .foregroundStyle(.indigo)
                            .font(.title3)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.3), value: quantity)
            }

            Text("Range: \(quantityRange.lowerBound) – \(quantityRange.upperBound)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Font Size Stepper ─────────────────────────────────────────────────
    private var fontSizeStepperCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Font Size", systemImage: "textformat.size")
                .font(.headline)
                .foregroundStyle(.orange)

            // step: 2 means each tap changes value by 2
            Stepper(
                value: $fontSize,
                in: fontRange,
                step: 2
            ) {
                HStack {
                    Text("Size: ")
                        .foregroundStyle(.secondary)
                    Text("\(Int(fontSize))pt")
                        .foregroundStyle(.orange)
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

            // Live preview of the font size
            Text("Live preview text")
                .font(.system(size: fontSize))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
                .animation(.spring(response: 0.3), value: fontSize)

            Text("Step size: 2pt  |  Range: \(Int(fontRange.lowerBound)) – \(Int(fontRange.upperBound))pt")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Star Rating Stepper ───────────────────────────────────────────────
    private var ratingStepperCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Star Rating", systemImage: "star.fill")
                .font(.headline)
                .foregroundStyle(.yellow)

            Stepper(
                "Rating: \(rating) / \(ratingRange.upperBound)",
                value: $rating,
                in: ratingRange
            )
            .padding()
            .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

            // Animated star display
            HStack(spacing: 8) {
                ForEach(1...ratingRange.upperBound, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .foregroundStyle(star <= rating ? .yellow : .gray.opacity(0.4))
                        .font(.title)
                        .scaleEffect(star <= rating ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: rating)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ── Summary Card ──────────────────────────────────────────────────────
    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Current Values (via @State)", systemImage: "scope")
                .font(.headline)

            Divider()

            summaryRow(label: "Quantity", value: "\(quantity)")
            summaryRow(label: "Font Size", value: "\(Int(fontSize))pt")
            summaryRow(label: "Rating", value: "\(rating) ★")
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }
}

#Preview {
    NavigationStack {
        StepperDemoView()
    }
}
