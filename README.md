# Layman — Business, Tech & Startups Made Simple

Layman is a simplified news reader that covers business, tech, and startups. The core idea: take complex news and present it in plain, everyday language — in layman's terms.

## Features
- **Welcome Screen**: Beautiful gradient background with a swipe-to-start action.
- **Authentication**: Secure login and sign-up powered by Supabase.
- **Home Screen**: 
  - Featured articles in a horizontal carousel.
  - "Today's Picks" in a vertical scrollable list.
  - Conversational headlines (7–9 words).
- **Content Screen**:
  - Full-width article photo.
  - 3 swipeable summary cards (2 sentences each, layman's terms).
  - Bookmark and Share functionality.
- **Ask Layman (AI Chat)**:
  - Context-aware AI chatbot using Google Gemini.
  - 3 tappable question suggestions per article.
  - 1-2 sentence responses in simple language.
- **Saved Screen**: Access all your bookmarked articles.
- **Profile Screen**: Manage your account and settings.

## Tech Stack
- **Frontend**: SwiftUI (iOS)
- **Backend**: Supabase (Auth & Database)
- **News API**: NewsData.io
- **AI API**: Google Gemini

## Setup Instructions

### 1. Prerequisites
- macOS with Xcode installed.
- A Supabase project (free tier).
- A NewsData.io API key (free tier).
- A Google Gemini API key (free tier).

### 2. Configuration
Open `Layman/Utils/Config.swift` and fill in your API keys:

```swift
struct Config {
    static let supabaseUrl = "YOUR_SUPABASE_URL"
    static let supabaseKey = "YOUR_SUPABASE_ANON_KEY"
    static let newsDataApiKey = "YOUR_NEWSDATA_API_KEY"
    static let geminiApiKey = "YOUR_GEMINI_API_KEY"
}
```

### 3. Supabase Database Setup
Run the following SQL in your Supabase SQL Editor to create the `saved_articles` table:

```sql
create table saved_articles (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users not null,
  article_id text not null,
  title text not null,
  image_url text,
  source_url text not null,
  category text,
  saved_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Set up Row Level Security (RLS)
alter table saved_articles enable row level security;

create policy "Users can only see their own saved articles"
  on saved_articles for select
  using (auth.uid() = user_id);

create policy "Users can only insert their own saved articles"
  on saved_articles for insert
  with check (auth.uid() = user_id);

create policy "Users can only delete their own saved articles"
  on saved_articles for delete
  using (auth.uid() = user_id);
```

### 4. Run the App
1. Open `Layman.xcodeproj` in Xcode.
2. Select an iOS Simulator or your physical device.
3. Press `Cmd + R` to build and run.

## AI Development Workflow
This project was built using **Trae IDE** with **Gemini-3-Flash-Preview**. 
- **Prompting**: Used high-level design specs and functional requirements.
- **Iteration**: Iteratively refined UI components (gradients, cards, animations) to match the mockup.
- **Debugging**: Used Trae's diagnostic tools to fix layout issues and API integration errors.
- **Context**: Leveraged `CLAUDE.md` to maintain project architecture and coding standards.

## Author
Developed by AJIL A as part of the Layman App Assignment.
