import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp = Date()
}

struct ChatScreen: View {
    let article: Article
    @State private var messages: [ChatMessage] = []
    @State private var inputText = ""
    @State private var isLoading = false
    @StateObject private var geminiService = GeminiService()
    @Environment(\.dismiss) var dismiss
    
    let suggestions = [
        "Where did Elon Musk go to college?",
        "How much did it cost to make Grok?",
        "How is this different than ChatGPT?"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag Indicator
            Capsule()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 6)
                .padding(.top, 12)
                .padding(.bottom, 20)
            
            // Header
            HStack {
                Text("Ask Layman")
                    .font(Theme.Fonts.headlineFont(size: 20))
                    .foregroundStyle(Theme.textDark)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.gray.opacity(0.3))
                        .font(.title2)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 20) {
                        // Initial Bot Message
                        BotMessageView(text: "Hi, I'm Layman! What can I answer for you?")
                        
                        // Suggestion Chips
                        if messages.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Question Suggestions")
                                    .font(Theme.Fonts.bodyFont(size: 14))
                                    .foregroundStyle(Theme.textLight)
                                    .padding(.horizontal, 24)
                                
                                ScrollView(.vertical, showsIndicators: false) {
                                    VStack(alignment: .leading, spacing: 10) {
                                        ForEach(suggestions, id: \.self) { suggestion in
                                            Button(action: { sendMessage(suggestion) }) {
                                                Text(suggestion)
                                                    .font(Theme.Fonts.bodyFont(size: 15))
                                                    .padding(.vertical, 12)
                                                    .padding(.horizontal, 20)
                                                    .background(Theme.primaryOrange.opacity(0.1))
                                                    .foregroundStyle(Theme.primaryOrange)
                                                    .cornerRadius(20)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                }
                            }
                            .padding(.top, 10)
                        }
                        
                        // Chat Messages
                        ForEach(messages) { message in
                            if message.isUser {
                                UserMessageView(text: message.text)
                                    .id(message.id)
                            } else {
                                BotMessageView(text: message.text)
                                    .id(message.id)
                            }
                        }
                        
                        if isLoading {
                            HStack {
                                ProgressView()
                                    .padding()
                                Spacer()
                            }
                            .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 20)
                }
                .onChange(of: messages.count) { _ in
                    if let lastMessage = messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            // Input Bar
            HStack(spacing: 12) {
                TextField("Type your question...", text: $inputText)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(25)
                    .onSubmit { sendMessage() }
                
                Button(action: { /* Voice input placeholder */ }) {
                    Image(systemName: "mic.fill")
                        .foregroundStyle(Theme.textLight)
                        .font(.title3)
                }
                
                Button(action: { sendMessage() }) {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(Theme.primaryOrange)
                        .clipShape(Circle())
                }
                .disabled(inputText.isEmpty || isLoading)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .background(Color.white)
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: -5)
        }
        .background(Color.white)
    }
    
    func sendMessage(_ text: String? = nil) {
        let content = text ?? inputText
        guard !content.isEmpty else { return }
        
        let userMessage = ChatMessage(text: content, isUser: true)
        messages.append(userMessage)
        inputText = ""
        isLoading = true
        
        Task {
            let response = await geminiService.generateResponse(prompt: content, context: article.content)
            await MainActor.run {
                isLoading = false
                let botMessage = ChatMessage(text: response, isUser: false)
                messages.append(botMessage)
            }
        }
    }
}

struct BotMessageView: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "sparkles")
                .foregroundStyle(.white)
                .padding(8)
                .background(Theme.primaryOrange)
                .clipShape(Circle())
                .frame(width: 32, height: 32)
            
            Text(text)
                .font(Theme.Fonts.bodyFont(size: 16))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.cardBackground)
                .cornerRadius(20, corners: [.topRight, .bottomLeft, .bottomRight])
                .foregroundStyle(Theme.textDark)
            
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct UserMessageView: View {
    let text: String
    
    var body: some View {
        HStack {
            Spacer()
            Text(text)
                .font(Theme.Fonts.bodyFont(size: 16))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Theme.primaryOrange)
                .cornerRadius(20, corners: [.topLeft, .bottomLeft, .bottomRight])
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 24)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

#Preview {
    ChatScreen(article: Article(
        id: "1",
        title: "This AI startup just raised $40M to build faster chips for ChatGPT",
        description: "Inside the race to build hardware that can keep up with the explosive growth of AI models like GPT-4.",
        content: "Detailed content here...",
        imageUrl: "https://picsum.photos/seed/ai/400/300",
        sourceUrl: "https://example.com",
        author: "John Doe",
        publishedAt: Date(),
        category: "Tech"
    ))
}
