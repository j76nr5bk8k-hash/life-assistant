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
    @AppStorage("lifeAssistant.savedTasks") private var savedTasks = "[]"

    private var pendingTasks: [TaskItem] {
        guard let data = savedTasks.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) else { return [] }
        return decoded.filter { !$0.isCompleted }.sorted { $0.dueDate < $1.dueDate }
    }

    private var overdueCount: Int {
        pendingTasks.filter { Calendar.current.startOfDay(for: $0.dueDate) < Calendar.current.startOfDay(for: .now) }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Dobrý den") {
                    Label("Vítejte v Life Assistantu", systemImage: "sun.max")
                    Text("Vaše rodina, domácnost a plány na jednom místě.")
                        .foregroundStyle(.secondary)
                }
                Section("Přehled úkolů") {
                    HStack {
                        Label("Otevřené úkoly", systemImage: "checklist")
                        Spacer()
                        Text("\(pendingTasks.count)")
                            .font(.title3.weight(.semibold))
                            .monospacedDigit()
                    }
                    if overdueCount > 0 {
                        Label("\(overdueCount) úkolů po termínu", systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                    if pendingTasks.isEmpty {
                        Text("Nemáte žádné otevřené úkoly.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(pendingTasks.prefix(3)) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                Label(item.dueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                                    .font(.caption)
                                    .foregroundStyle(Calendar.current.startOfDay(for: item.dueDate) < Calendar.current.startOfDay(for: .now) ? .red : .secondary)
                            }
                        }
                    }
                    NavigationLink("Zobrazit všechny úkoly", destination: TasksView())
                }
                Section("Rychlý přístup") {
                    NavigationLink("AI asistent", destination: AssistantView())
                    NavigationLink("Rodinný přehled", destination: FamilyView())
                }
            }
            .navigationTitle("Life Assistant")
        }
    }
}

struct TaskItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var dueDate: Date
    var isCompleted = false
}

struct TasksView: View {
    @State private var task = ""
    @State private var dueDate = Calendar.current.startOfDay(for: .now)
    @State private var tasks: [TaskItem] = []
    @AppStorage("lifeAssistant.savedTasks") private var savedTasks = "[]"

    private var pendingTasks: [TaskItem] {
        tasks.filter { !$0.isCompleted }.sorted { $0.dueDate < $1.dueDate }
    }

    private var completedTasks: [TaskItem] {
        tasks.filter(\.isCompleted)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Přidat úkol") {
                    TextField("Co je potřeba udělat?", text: $task)
                    DatePicker("Termín", selection: $dueDate, displayedComponents: .date)
                    Button {
                        addTask()
                    } label: {
                        Label("Přidat úkol", systemImage: "plus.circle.fill")
                    }
                    .disabled(task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section("K dokončení") {
                    if pendingTasks.isEmpty {
                        Text("Vše hotovo. Zatím tu nejsou žádné otevřené úkoly.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(pendingTasks) { item in
                        taskRow(item)
                    }
                    .onDelete { offsets in
                        deleteTasks(from: pendingTasks, at: offsets)
                    }
                }

                if !completedTasks.isEmpty {
                    Section("Hotovo") {
                        ForEach(completedTasks) { item in
                            taskRow(item)
                        }
                        .onDelete { offsets in
                            deleteTasks(from: completedTasks, at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Plán")
            .toolbar {
                EditButton()
            }
        }
        .onAppear(perform: loadTasks)
        .onChange(of: tasks) { _, newTasks in
            saveTasks(newTasks)
        }
    }

    @ViewBuilder
    private func taskRow(_ item: TaskItem) -> some View {
        HStack(spacing: 12) {
            Button {
                toggleTask(item)
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(item.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .strikethrough(item.isCompleted)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                Label(item.dueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func addTask() {
        let title = task.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        tasks.append(TaskItem(title: title, dueDate: dueDate))
        task = ""
        dueDate = Calendar.current.startOfDay(for: .now)
    }

    private func toggleTask(_ item: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == item.id }) else { return }
        tasks[index].isCompleted.toggle()
    }

    private func deleteTasks(from section: [TaskItem], at offsets: IndexSet) {
        let ids = offsets.map { section[$0].id }
        tasks.removeAll { ids.contains($0.id) }
    }

    private func loadTasks() {
        guard let data = savedTasks.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) else { return }
        tasks = decoded
    }

    private func saveTasks(_ value: [TaskItem]) {
        guard let data = try? JSONEncoder().encode(value),
              let encoded = String(data: data, encoding: .utf8) else { return }
        savedTasks = encoded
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
