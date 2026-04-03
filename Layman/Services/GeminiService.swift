//import Foundation
//import Combine
//class GeminiService: ObservableObject {
//    @Published var isLoading = false
//    @Published var error: Error?
//    
//    // ChatGPT (OpenAI Responses API)
//    private let apiKey = Config.openAIApiKey
//    private let baseUrl = "https://api.openai.com/v1/responses"
//    
//    func generateResponse(prompt: String, context: String) async -> String? {
//        guard !apiKey.isEmpty else { 
//            let errorMsg = "OpenAI API key is missing."
//            print(errorMsg)
//            return errorMsg
//        }
//        
//        guard let url = URL(string: baseUrl) else {
//            let errorMsg = "Invalid OpenAI API URL"
//            print(errorMsg)
//            return errorMsg
//        }
//        
//        let fullPrompt = """
//        You are 'Layman', an AI assistant for a news app that explains business, tech, and startups in simple, everyday language.
//        
//        Article Context:
//        \(context)
//        
//        User Question:
//        \(prompt)
//        
//        Rules:
//        1. Keep the response to 1-2 sentences maximum.
//        2. Use layman's terms - simple, casual, and easy to understand.
//        3. Be conversational and helpful.
//        """
//        
//        let body: [String: Any] = [
//            "model": Config.openAIModel,
//            "input": [
//                ["role": "system", "content": "You are Layman. Answer in 1-2 short sentences, in simple everyday language."],
//                ["role": "user", "content": fullPrompt]
//            ],
//            "temperature": 0.7,
//            "max_output_tokens": 150
//        ]
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
//        
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: body)
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
//                let errorBody = String(data: data, encoding: .utf8) ?? "No response body"
//                let errorMsg = "OpenAI API Error (HTTP \(httpResponse.statusCode)): \(errorBody)"
//                print(errorMsg)
//                return errorMsg
//            }
//            
//            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
//                // Common convenience field
//                if let outputText = json["output_text"] as? String, !outputText.isEmpty {
//                    return outputText.trimmingCharacters(in: .whitespacesAndNewlines)
//                }
//                
//                // Otherwise, walk `output` items looking for assistant message text.
//                if let output = json["output"] as? [[String: Any]] {
//                    for item in output {
//                        guard (item["type"] as? String) == "message" else { continue }
//                        guard (item["role"] as? String) == "assistant" else { continue }
//                        if let content = item["content"] as? [[String: Any]] {
//                            for part in content {
//                                if let type = part["type"] as? String, type == "output_text",
//                                   let text = part["text"] as? String {
//                                    return text.trimmingCharacters(in: .whitespacesAndNewlines)
//                                }
//                                // Some variants may return `type: text`
//                                if let type = part["type"] as? String, type == "text",
//                                   let text = part["text"] as? String {
//                                    return text.trimmingCharacters(in: .whitespacesAndNewlines)
//                                }
//                            }
//                        }
//                    }
//                }
//            }
//        } catch {
//            let errorMsg = "OpenAI API Request Failed: \(error.localizedDescription)"
//            print(errorMsg)
//            return errorMsg
//        }
//        
//        let fallbackMsg = "Sorry, I couldn't process that. Could you try asking in a different way?"
//        print(fallbackMsg)
//        return fallbackMsg
//    }
//}

//
import Foundation
import Combine

//class GeminiService: ObservableObject {
//    @Published var isLoading = false
//    @Published var error: Error?
//    
//    private let apiKey = Config.geminiApiKey
//    private var baseUrl: String {
//        "https://generativelanguage.googleapis.com/v1beta/models/\(Config.geminiModel):generateContent"
//    }
//
//    func generateResponse(prompt: String, context: String) async -> String? {
//        
//        guard let url = URL(string: "\(baseUrl)?key=\(apiKey)") else {
//            return "Invalid Gemini URL"
//        }
////    func generateResponse(prompt: String, context: String) async -> String? {
////        
////        guard !apiKey.isEmpty else {
////            return "Gemini API key is missing."
////        }
////        
////        guard let url = URL(string: "\(baseUrl)?key=\(apiKey)") else {
////            return "Invalid Gemini URL"
////        }
//        
//        let fullPrompt = """
//        You are 'Layman', an AI assistant for a news app that explains business, tech, and startups in simple terms.
//
//        Article Context:
//        \(context)
//
//        User Question:
//        \(prompt)
//
//        Rules:
//        - Answer in 1-2 sentences only
//        - Use simple, everyday language
//        - Be clear and conversational
//        """
//        
//        let body: [String: Any] = [
//            "contents": [
//                [
//                    "parts": [
//                        ["text": fullPrompt]
//                    ]
//                ]
//            ]
//        ]
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: body)
//            
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            if let httpResponse = response as? HTTPURLResponse,
//               httpResponse.statusCode != 200 {
//                let errorBody = String(data: data, encoding: .utf8) ?? ""
//                return "Gemini API Error: \(errorBody)"
//            }
//            
//            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//               let candidates = json["candidates"] as? [[String: Any]],
//               let content = candidates.first?["content"] as? [String: Any],
//               let parts = content["parts"] as? [[String: Any]],
//               let text = parts.first?["text"] as? String {
//                
//                return text.trimmingCharacters(in: .whitespacesAndNewlines)
//            }
//            
//        } catch {
//            return "Request failed: \(error.localizedDescription)"
//        }
//        
//        return "Sorry, I couldn’t answer that. Try again."
//    }
//}

//
//class GeminiService: ObservableObject {
//    @Published var isLoading = false
//    @Published var error: Error?
//    
//    private let apiKey = Config.geminiApiKey
//    
//    private var baseUrl: String {
//        "https://generativelanguage.googleapis.com/v1beta/models/\(Config.geminiModel):generateContent"
//    }
//
//    func generateResponse(prompt: String, context: String) async -> String? {
//        
//        guard let url = URL(string: "\(baseUrl)?key=\(apiKey)") else {
//            return "Invalid Gemini URL"
//        }
//        
//        let fullPrompt = """
//        Explain simply:
//        \(prompt)
//        """
//        
//        let body: [String: Any] = [
//            "contents": [
//                [
//                    "parts": [
//                        ["text": fullPrompt]
//                    ]
//                ]
//            ]
//        ]
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: body)
//            
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            if let httpResponse = response as? HTTPURLResponse,
//               httpResponse.statusCode != 200 {
//                let errorBody = String(data: data, encoding: .utf8) ?? ""
//                return "Gemini API Error: \(errorBody)"
//            }
//            
//            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//               let candidates = json["candidates"] as? [[String: Any]],
//               let content = candidates.first?["content"] as? [String: Any],
//               let parts = content["parts"] as? [[String: Any]],
//               let text = parts.first?["text"] as? String {
//                
//                return text.trimmingCharacters(in: .whitespacesAndNewlines)
//            }
//            
//        } catch {
//            return "Request failed: \(error.localizedDescription)"
//        }
//        
//        return "No response"
//    }
//}
//import Foundation
//
//class GeminiService: ObservableObject {
//    
//    private let apiKey = Config.openAIApiKey
//    private let url = "https://api.openai.com/v1/responses"
//    
//    func generateResponse(prompt: String, context: String) async -> String {
//        
//        guard let requestURL = URL(string: url) else {
//            return "Invalid URL"
//        }
//        
//        let fullPrompt = """
//        Explain in simple words:
//
//        \(prompt)
//        """
//        
//        let body: [String: Any] = [
//            "model": Config.openAIModel,
//            "input": [
//                ["role": "user", "content": fullPrompt]
//            ],
//            "max_output_tokens": 100
//        ]
//        
//        var request = URLRequest(url: requestURL)
//        request.httpMethod = "POST"
//        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: body)
//            
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
//                let err = String(data: data, encoding: .utf8) ?? ""
//                return "OpenAI Error: \(err)"
//            }
//            
//            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
//                
//                if let text = json["output_text"] as? String {
//                    return text.trimmingCharacters(in: .whitespacesAndNewlines)
//                }
//                
//                if let output = json["output"] as? [[String: Any]] {
//                    for item in output {
//                        if let content = item["content"] as? [[String: Any]] {
//                            for part in content {
//                                if let text = part["text"] as? String {
//                                    return text
//                                }
//                            }
//                        }
//                    }
//                }
//            }
//            
//        } catch {
//            return "Error: \(error.localizedDescription)"
//        }
//        
//        return "No response"
//    }
//}



//import Foundation
//
//class GeminiService: ObservableObject {
//    
//    private let apiKey = Config.groqApiKey
//    private let url = "https://api.groq.com/openai/v1/chat/completions"
//    
//    func generateResponse(prompt: String, context: String) async -> String {
//        
//        guard let requestURL = URL(string: url) else {
//            return "Invalid URL"
//        }
//        
//        let fullPrompt = """
//        You are Layman AI. Explain in simple words.
//
//        Context:
//        \(context)
//
//        Question:
//        \(prompt)
//
//        Answer in 1-2 simple sentences.
//        """
//        
//        let body: [String: Any] = [
//            "model": "llama3-8b-8192", // fast + free
//            "messages": [
//                ["role": "user", "content": fullPrompt]
//            ],
//            "temperature": 0.7
//        ]
//        
//        var request = URLRequest(url: requestURL)
//        request.httpMethod = "POST"
//        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        do {
//            request.httpBody = try JSONSerialization.data(withJSONObject: body)
//            
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
//                let err = String(data: data, encoding: .utf8) ?? ""
//                return "Groq Error: \(err)"
//            }
//            
//            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//               let choices = json["choices"] as? [[String: Any]],
//               let message = choices.first?["message"] as? [String: Any],
//               let content = message["content"] as? String {
//                
//                return content.trimmingCharacters(in: .whitespacesAndNewlines)
//            }
//            
//        } catch {
//            return "Error: \(error.localizedDescription)"
//        }
//        
//        return "No response"
//    }
//}



import Foundation

class GeminiService: ObservableObject {
    
    private let apiKey = Config.groqApiKey
    private let url = "https://api.groq.com/openai/v1/chat/completions"
    
    func generateResponse(prompt: String, context: String) async -> String {
        
        // ✅ Check API key first
        guard !apiKey.isEmpty else {
            return "❌ GROQ API Key missing"
        }
        
        guard let requestURL = URL(string: url) else {
            return "Invalid URL"
        }
        
        let fullPrompt = """
        You are Layman AI. Explain in simple words.

        Context:
        \(context)

        Question:
        \(prompt)

        Answer in 1-2 simple sentences.
        """
        
        // ✅ Correct body
        let body: [String: Any] = [
            "model": "llama-3.3-70b-versatile",     // ✅ recommended
            "messages": [
                ["role": "user", "content": fullPrompt]
            ],
            "temperature": 0.7,
            "max_tokens": 100   // ✅ add this
        ]
        
        var request = URLRequest(url: requestURL)
        request.httpMethod = "POST"
        
        // ✅ Correct headers
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // ✅ Debug print (important)
            if let http = response as? HTTPURLResponse {
                print("Status:", http.statusCode)
            }
            
            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                let err = String(data: data, encoding: .utf8) ?? ""
                print("❌ Error:", err)
                return "Groq Error: \(err)"
            }
            
            // ✅ Correct parsing
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let choices = json["choices"] as? [[String: Any]],
               let message = choices.first?["message"] as? [String: Any],
               let content = message["content"] as? String {
                
                return content.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            
        } catch {
            print("❌ Exception:", error.localizedDescription)
            return "Error: \(error.localizedDescription)"
        }
        
        return "No response"
    }
}
