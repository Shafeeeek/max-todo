//
//  ContentView.swift
//  max
//
//  Created by shafeek macbook pro on 05/03/2026.
//

import SwiftUI

// MARK: - Models

struct TodoItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
    var priority: Priority = .medium
    var createdAt: Date = Date()

    enum Priority: String, CaseIterable, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"

        var color: Color {
            switch self {
            case .low:    return Color(hex: "#4ECDC4")
            case .medium: return Color(hex: "#FFD93D")
            case .high:   return Color(hex: "#FF6B6B")
            }
        }

        var icon: String {
            switch self {
            case .low:    return "arrow.down.circle.fill"
            case .medium: return "minus.circle.fill"
            case .high:   return "arrow.up.circle.fill"
            }
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Content View (Router)

struct ContentView: View {
    @Environment(AuthManager.self) private var auth
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    var body: some View {
        Group {
            if auth.isLoggedIn {
                TodoListView()
            } else if !hasSeenWelcome {
                WelcomeView(hasSeenWelcome: $hasSeenWelcome)
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut(duration: 0.4), value: auth.isLoggedIn)
    }
}

// MARK: - Welcome / Onboarding View

struct WelcomeView: View {
    @Binding var hasSeenWelcome: Bool
    @State private var currentPage = 0
    @State private var animateIn = false

    let pages: [(icon: String, title: String, subtitle: String, color: Color)] = [
        ("checkmark.seal.fill",  "Welcome to Max",        "Your sleek, minimal task manager built for focus and flow.",                Color(hex: "#6C63FF")),
        ("star.fill",            "Prioritize Smartly",    "Tag tasks as Low, Medium, or High priority — and tackle what matters most.", Color(hex: "#FF6B6B")),
        ("bolt.fill",            "Stay in the Zone",      "Add, complete, and delete tasks with satisfying speed. No clutter.",         Color(hex: "#4ECDC4")),
    ]

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [pages[currentPage].color.opacity(0.15), Color(hex: "#0D0D1A")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.6), value: currentPage)

            VStack(spacing: 0) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(pages[currentPage].color.opacity(0.18))
                        .frame(width: 140, height: 140)
                    Circle()
                        .fill(pages[currentPage].color.opacity(0.30))
                        .frame(width: 100, height: 100)
                    Image(systemName: pages[currentPage].icon)
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(pages[currentPage].color)
                }
                .scaleEffect(animateIn ? 1 : 0.5)
                .opacity(animateIn ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: animateIn)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: currentPage)

                Spacer().frame(height: 44)

                // Title
                Text(pages[currentPage].title)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .id("title-\(currentPage)")

                Spacer().frame(height: 16)

                // Subtitle
                Text(pages[currentPage].subtitle)
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 40)
                    .transition(.opacity)
                    .id("sub-\(currentPage)")

                Spacer()

                // Page dots
                HStack(spacing: 10) {
                    ForEach(0..<pages.count, id: \.self) { idx in
                        Capsule()
                            .fill(idx == currentPage ? pages[currentPage].color : Color.white.opacity(0.25))
                            .frame(width: idx == currentPage ? 28 : 8, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                    }
                }

                Spacer().frame(height: 40)

                // CTA Button
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        if currentPage < pages.count - 1 {
                            currentPage += 1
                        } else {
                            hasSeenWelcome = true
                        }
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            LinearGradient(
                                colors: [pages[currentPage].color, pages[currentPage].color.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(18)
                        .shadow(color: pages[currentPage].color.opacity(0.5), radius: 16, x: 0, y: 8)
                }
                .padding(.horizontal, 28)
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                Spacer().frame(height: 20)

                // Skip
                if currentPage < pages.count - 1 {
                    Button("Skip") {
                        withAnimation { hasSeenWelcome = true }
                    }
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.4))
                }

                Spacer().frame(height: 40)
            }
        }
        .onAppear { withAnimation { animateIn = true } }
    }
}

// MARK: - Todo List View

struct TodoListView: View {
    @Environment(AuthManager.self) private var auth
    @State private var showLogoutConfirm = false
    @State private var todos: [TodoItem] = []
    @State private var showingAddSheet = false
    @State private var filterCompleted = false
    @State private var searchText = ""
    @State private var selectedFilter: TodoItem.Priority? = nil

    var filteredTodos: [TodoItem] {
        todos.filter { item in
            let matchesSearch = searchText.isEmpty || item.title.lowercased().contains(searchText.lowercased())
            let matchesCompleted = !filterCompleted || !item.isCompleted
            let matchesPriority = selectedFilter == nil || item.priority == selectedFilter
            return matchesSearch && matchesCompleted && matchesPriority
        }
    }

    var completedCount: Int { todos.filter { $0.isCompleted }.count }

    var body: some View {
        ZStack {
            Color(hex: "#0D0D1A").ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Search
                searchBar

                // Filter chips
                filterChips

                // Stats bar
                statsBar

                // List
                if filteredTodos.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredTodos) { item in
                                TodoRowView(item: item) {
                                    toggleTodo(item)
                                } onDelete: {
                                    deleteTodo(item)
                                }
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .move(edge: .top)),
                                    removal: .opacity.combined(with: .move(edge: .trailing))
                                ))
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 100)
                    }
                }
            }

            // FAB
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { showingAddSheet = true }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#6C63FF"), Color(hex: "#4ECDC4")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 62, height: 62)
                                .shadow(color: Color(hex: "#6C63FF").opacity(0.55), radius: 18, x: 0, y: 8)
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 36)
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddTodoView { newItem in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    todos.insert(newItem, at: 0)
                }
            }
        }
    }

    // MARK: - Header
    private var headerView: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Tasks")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                Text("\(todos.count) total · \(completedCount) done")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.45))
            }
            Spacer()
            HStack(spacing: 10) {
                Button(action: { withAnimation { filterCompleted.toggle() } }) {
                    Image(systemName: filterCompleted ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 18))
                        .foregroundColor(filterCompleted ? Color(hex: "#6C63FF") : Color.white.opacity(0.5))
                        .frame(width: 42, height: 42)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                }
                Button(action: { showLogoutConfirm = true }) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 16))
                        .foregroundColor(Color(hex: "#FF6B6B").opacity(0.7))
                        .frame(width: 42, height: 42)
                        .background(Color(hex: "#FF6B6B").opacity(0.1))
                        .cornerRadius(12)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 14)
        .confirmationDialog("Sign Out", isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) { auth.logout() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }

    // MARK: - Search
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color.white.opacity(0.35))
                .font(.system(size: 16))
            TextField("", text: $searchText)
                .placeholder(when: searchText.isEmpty) {
                    Text("Search tasks…").foregroundColor(Color.white.opacity(0.3))
                }
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.white)
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.white.opacity(0.3))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 46)
        .background(Color.white.opacity(0.07))
        .cornerRadius(14)
        .padding(.horizontal, 20)
    }

    // MARK: - Filter Chips
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(label: "All", color: Color(hex: "#6C63FF"), isSelected: selectedFilter == nil) {
                    withAnimation { selectedFilter = nil }
                }
                ForEach(TodoItem.Priority.allCases, id: \.self) { priority in
                    FilterChip(label: priority.rawValue, color: priority.color, isSelected: selectedFilter == priority) {
                        withAnimation { selectedFilter = selectedFilter == priority ? nil : priority }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Stats Bar
    private var statsBar: some View {
        HStack(spacing: 12) {
            StatCard(value: todos.filter { $0.priority == .high && !$0.isCompleted }.count, label: "Urgent", color: Color(hex: "#FF6B6B"))
            StatCard(value: todos.filter { !$0.isCompleted }.count, label: "Pending", color: Color(hex: "#FFD93D"))
            StatCard(value: completedCount, label: "Done", color: Color(hex: "#4ECDC4"))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color(hex: "#6C63FF").opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "tray.fill")
                    .font(.system(size: 38))
                    .foregroundColor(Color(hex: "#6C63FF").opacity(0.5))
            }
            Text("No tasks here")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Color.white.opacity(0.5))
            Text("Tap + to add your first task")
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(Color.white.opacity(0.3))
            Spacer()
        }
    }

    // MARK: - Actions
    private func toggleTodo(_ item: TodoItem) {
        if let idx = todos.firstIndex(where: { $0.id == item.id }) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                todos[idx].isCompleted.toggle()
            }
        }
    }

    private func deleteTodo(_ item: TodoItem) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            todos.removeAll { $0.id == item.id }
        }
    }
}

// MARK: - Todo Row View

struct TodoRowView: View {
    let item: TodoItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    @State private var offset: CGFloat = 0
    @State private var showDelete = false

    var body: some View {
        ZStack(alignment: .trailing) {
            // Delete background
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(hex: "#FF6B6B").opacity(0.85))
                .frame(height: 74)
                .overlay(
                    Image(systemName: "trash.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .padding(.trailing, 24),
                    alignment: .trailing
                )

            // Main card
            HStack(spacing: 14) {
                // Checkbox
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .stroke(item.isCompleted ? item.priority.color : Color.white.opacity(0.2), lineWidth: 2)
                            .frame(width: 28, height: 28)
                        if item.isCompleted {
                            Circle()
                                .fill(item.priority.color)
                                .frame(width: 28, height: 28)
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(item.isCompleted ? Color.white.opacity(0.35) : .white)
                        .strikethrough(item.isCompleted, color: Color.white.opacity(0.35))
                        .lineLimit(2)
                    HStack(spacing: 6) {
                        Image(systemName: item.priority.icon)
                            .font(.system(size: 11))
                            .foregroundColor(item.priority.color)
                        Text(item.priority.rawValue)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(item.priority.color)
                    }
                }

                Spacer()

                // Priority dot
                Circle()
                    .fill(item.priority.color)
                    .frame(width: 8, height: 8)
                    .shadow(color: item.priority.color.opacity(0.8), radius: 4)
            }
            .padding(.horizontal, 18)
            .frame(height: 74)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                    )
            )
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation.width < 0 {
                            offset = max(value.translation.width, -80)
                        }
                    }
                    .onEnded { value in
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            if value.translation.width < -60 {
                                offset = -80
                                showDelete = true
                            } else {
                                offset = 0
                                showDelete = false
                            }
                        }
                    }
            )
            .onTapGesture {
                if showDelete {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        offset = 0
                        showDelete = false
                    }
                }
            }
        }
        .frame(height: 74)
        .onLongPressGesture {
            onDelete()
        }
    }
}

// MARK: - Add Todo Sheet

struct AddTodoView: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var selectedPriority: TodoItem.Priority = .medium
    @State private var animateIn = false
    let onAdd: (TodoItem) -> Void

    var body: some View {
        ZStack {
            Color(hex: "#0D0D1A").ignoresSafeArea()

            VStack(spacing: 28) {
                // Handle
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)

                // Title
                Text("New Task")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                // Text field
                VStack(alignment: .leading, spacing: 10) {
                    Text("TASK NAME")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.35))
                        .tracking(1.5)

                    TextField("", text: $title)
                        .placeholder(when: title.isEmpty) {
                            Text("What needs to be done?").foregroundColor(Color.white.opacity(0.25))
                        }
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .padding(16)
                        .background(Color.white.opacity(0.07))
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color(hex: "#6C63FF").opacity(title.isEmpty ? 0 : 0.6), lineWidth: 1.5)
                        )
                }
                .padding(.horizontal, 24)

                // Priority picker
                VStack(alignment: .leading, spacing: 12) {
                    Text("PRIORITY")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white.opacity(0.35))
                        .tracking(1.5)
                        .padding(.horizontal, 24)

                    HStack(spacing: 12) {
                        ForEach(TodoItem.Priority.allCases, id: \.self) { priority in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedPriority = priority
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: priority.icon)
                                        .font(.system(size: 14))
                                    Text(priority.rawValue)
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(selectedPriority == priority ? .white : priority.color.opacity(0.7))
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(selectedPriority == priority ? priority.color : priority.color.opacity(0.1))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(priority.color.opacity(selectedPriority == priority ? 0 : 0.3), lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }

                Spacer()

                // Add Button
                Button(action: {
                    guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    let newItem = TodoItem(title: title.trimmingCharacters(in: .whitespaces), priority: selectedPriority)
                    onAdd(newItem)
                    dismiss()
                }) {
                    Text("Add Task")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            LinearGradient(
                                colors: title.isEmpty
                                    ? [Color.white.opacity(0.1), Color.white.opacity(0.05)]
                                    : [Color(hex: "#6C63FF"), Color(hex: "#4ECDC4")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(18)
                        .shadow(
                            color: title.isEmpty ? .clear : Color(hex: "#6C63FF").opacity(0.4),
                            radius: 14, x: 0, y: 6
                        )
                }
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
                .animation(.easeInOut(duration: 0.2), value: title.isEmpty)
            }
        }
        .presentationDetents([.height(440)])
        .presentationCornerRadius(28)
        .presentationBackground(Color(hex: "#0D0D1A"))
    }
}

// MARK: - Supporting Views

struct FilterChip: View {
    let label: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? .white : color.opacity(0.8))
                .padding(.horizontal, 16)
                .frame(height: 34)
                .background(isSelected ? color : color.opacity(0.12))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(color.opacity(isSelected ? 0 : 0.25), lineWidth: 1)
                )
        }
    }
}

struct StatCard: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(Color.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.08))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Placeholder Extension

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
