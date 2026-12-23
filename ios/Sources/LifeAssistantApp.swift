import SwiftUI

@main
struct LifeAssistantApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Domů", systemImage: "house") }
            TasksView()
                .tabItem { Label("Plán", systemImage: "calendar") }
            AssistantView()
                .tabItem { Label("AI asistent", systemImage: "sparkles") }
            FamilyView()
                .tabItem { Label("Rodina", systemImage: "person.2") }
            MoreView()
                .tabItem { Label("Další", systemImage: "square.grid.2x2") }
        }
        .tint(.indigo)
    }
}

struct HomeView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Dobrý den") {
                    Label("Vítejte v Life Assistantu", systemImage: "sun.max")
                    Text("Vaše rodina, domácnost a plány na jednom místě.")
                        .foregroundStyle(.secondary)
                }
                Section("Rychlý přístup") {
                    NavigationLink("Moje úkoly", destination: TasksView())
                    NavigationLink("AI asistent", destination: AssistantView())
                    NavigationLink("Rodinný přehled", destination: FamilyView())
                }
            }
            .navigationTitle("Life Assistant")
        }
    }
}

struct TasksView: View {
    @State private var task = ""
    @State private var tasks: [String] = []
    @AppStorage("lifeAssistant.savedTasks") private var savedTasks = "[]"

    var body: some View {
        NavigationStack {
            List {
                Section("Přidat úkol") {
                    HStack {
                        TextField("Co je potřeba udělat?", text: $task)
                        Button("Přidat") {
                            let value = task.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !value.isEmpty else { return }
                            tasks.append(value)
                            task = ""
                        }
                        .disabled(task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                Section("Úkoly") {
                    if tasks.isEmpty {
                        Text("Zatím tu nejsou žádné úkoly.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(tasks.indices, id: \.self) { index in
                        Text(tasks[index])
                    }
                    .onDelete { tasks.remove(atOffsets: $0) }
                }
            }
            .navigationTitle("Plán")
        }
        .onAppear {
            if let data = savedTasks.data(using: .utf8),
               let decoded = try? JSONDecoder().decode([String].self, from: data) {
                tasks = decoded
            }
        }
        .onChange(of: tasks) { _, newTasks in
            guard let data = try? JSONEncoder().encode(newTasks),
                  let encoded = String(data: data, encoding: .utf8) else { return }
            savedTasks = encoded
        }
    }
}

struct AssistantView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "AI asistent",
                systemImage: "sparkles",
                description: Text("Připravujeme bezpečné propojení s AI. Asistent bude navrhovat kroky a před provedením akce si vyžádá potvrzení.")
            )
            .navigationTitle("AI asistent")
        }
    }
}

struct FamilyView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Rodina",
                systemImage: "person.2",
                description: Text("Rodinné sdílení úkolů a kalendáře bude doplněno v další etapě.")
            )
            .navigationTitle("Rodina")
        }
    }
}

struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                Label("Domácnost", systemImage: "house")
                Label("Rostliny", systemImage: "leaf")
                Label("Finance", systemImage: "chart.pie")
                Label("Nákupy", systemImage: "cart")
                Label("Návyky", systemImage: "repeat")
                Label("Nastavení", systemImage: "gearshape")
            }
            .navigationTitle("Další")
        }
    }
}
