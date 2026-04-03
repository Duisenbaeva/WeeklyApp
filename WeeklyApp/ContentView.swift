import SwiftUI

// MARK: - ContentView
// Main navigation hub using TabView to organize Week 9 and Week 10 features.

struct ContentView: View {
    var body: some View {
        TabView {
            // Week 9 Tab
            Week9NavigationView()
                .tabItem {
                    Label("Week 9", systemImage: "9.circle.fill")
                }

            // Week 10 Tab
            Week10NavigationView()
                .tabItem {
                    Label("Week 10", systemImage: "10.circle.fill")
                }
        }
        .tint(.purple)
    }
}

// MARK: - Week 9 Navigation
struct Week9NavigationView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Week 9 Topics") {
                    NavigationLink("🎨 Radial Gradient UI") {
                        RadialGradientView()
                    }
                    NavigationLink("➕ Stepper Integration") {
                        StepperDemoView()
                    }
                    NavigationLink("📅 DatePicker Implementation") {
                        DatePickerDemoView()
                    }
                    NavigationLink("🔄 State & Binding") {
                        StateBindingView()
                    }
                }
            }
            .navigationTitle("Week 9")
        }
    }
}

// MARK: - Week 10 Navigation
struct Week10NavigationView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Week 10 Topics") {
                    NavigationLink("📋 Form Handling") {
                        FormDemoView()
                    }
                    NavigationLink("✨ Animations") {
                        AnimationDemoView()
                    }
                    NavigationLink("🎯 Full Feature Demo") {
                        FullFeatureDemoView()
                    }
                }
            }
            .navigationTitle("Week 10")
        }
    }
}

#Preview {
    ContentView()
}
