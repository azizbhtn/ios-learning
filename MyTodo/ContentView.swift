import SwiftUI

struct TaskItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isDone: Bool = false
}

struct ContentView: View {
    @AppStorage("savedTasksJSON") private var savedData: String = ""
    @State private var tasks: [TaskItem] = []
    @State private var newTask: String = ""

    @State private var showEdit = false
    @State private var editingID: UUID?
    @State private var editText: String = ""

    var remaining: Int {
        tasks.filter { !$0.isDone }.count
    }

    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    TextField("Новая задача", text: $newTask)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            addTask()
                        }

                    Button("Добавить") {
                        addTask()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()

                if tasks.isEmpty {
                    Spacer()
                    ContentUnavailableView(
                        "Пока нет задач",
                        systemImage: "checklist",
                        description: Text("Добавьте первую задачу в поле выше")
                    )
                    Spacer()
                } else {
                    List {
                        ForEach($tasks) { $task in
                            Button {
                                withAnimation {
                                    task.isDone.toggle()
                                }
                                save()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                                        .font(.title2)
                                        .foregroundStyle(task.isDone ? .green : .secondary)
                                    Text(task.title)
                                        .font(.body)
                                        .strikethrough(task.isDone)
                                        .foregroundStyle(task.isDone ? .secondary : .primary)
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .leading) {
                                Button("Изменить") {
                                    editingID = task.id
                                    editText = task.title
                                    showEdit = true
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete { indexSet in
                            tasks.remove(atOffsets: indexSet)
                            save()
                        }
                    }
                    .listStyle(.insetGrouped)

                    VStack(spacing: 6) {
                        ProgressView(value: Double(tasks.count - remaining), total: Double(tasks.count))
                            .tint(.green)
                        Text("Осталось: \(remaining) из \(tasks.count)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
            .navigationTitle("Мои дела")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Очистить") {
                        withAnimation {
                            tasks.removeAll { $0.isDone }
                        }
                        save()
                    }
                    .disabled(!tasks.contains { $0.isDone })
                }
            }
            .alert("Изменить задачу", isPresented: $showEdit) {
                TextField("Название", text: $editText)
                Button("Сохранить") {
                    saveEdit()
                }
                Button("Отмена", role: .cancel) {}
            }
            .onAppear {
                load()
            }
        }
        .tint(.indigo)
    }

    func addTask() {
        let text = newTask.trimmingCharacters(in: .whitespaces)
        if !text.isEmpty {
            withAnimation {
                tasks.append(TaskItem(title: text))
            }
            newTask = ""
            save()
        }
    }

    func saveEdit() {
        let text = editText.trimmingCharacters(in: .whitespaces)
        if !text.isEmpty,
           let index = tasks.firstIndex(where: { $0.id == editingID }) {
            tasks[index].title = text
            save()
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(tasks),
           let text = String(data: data, encoding: .utf8) {
            savedData = text
        }
    }

    func load() {
        if let data = savedData.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = decoded
        }
    }
}

#Preview {
    ContentView()
}
