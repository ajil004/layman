# Layman Development Guide

## Project Structure
- `Layman/Models`: Data structures for articles, user profiles, etc.
- `Layman/Views`: SwiftUI views organized by screen (Welcome, Home, Content, Chat, etc.)
- `Layman/ViewModels`: State management and business logic for each view.
- `Layman/Services`: API clients (Supabase, NewsData, Gemini).
- `Layman/Utils`: Theme, Constants, Extensions.

## Coding Style
- Follow MVVM pattern.
- Use SwiftUI for all UI components.
- Keep business logic in ViewModels.
- Use `EnvironmentObject` for global state (like current user session).
- Prefer `async/await` for asynchronous operations.

## APIs
- **Supabase**: Auth and database.
- **NewsData.io**: News articles.
- **Google Gemini**: AI chatbot.

## Design
- Primary colors: Orange, Peach, Cream, Beige.
- Typography: Bold headlines, readable body text.
- Animations: Smooth transitions, swipeable cards.
