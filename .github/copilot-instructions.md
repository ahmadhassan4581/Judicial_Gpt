# 🤖 Copilot Instructions for Test_Judicial_GPT

This document provides essential context for AI coding agents working in this codebase.

## 🏗 Architecture Overview

This is a React-based chat application with judicial domain expertise, built using:
- **Frontend**: Vite + React + TailwindCSS
- **Authentication**: Supabase Auth
- **AI Integration**: OpenAI/Groq for chat responses
- **Storage**: Supabase for data persistence
- **File Processing**: OCR capabilities for document analysis

### Key Components
- `src/App.jsx`: Main application container with chat interface and sidebar
- `src/components/AuthScreen.jsx`: Authentication UI (login/signup)
- `src/hooks/useAuth.jsx`: Authentication state management with Supabase
- `src/hooks/useTheme.jsx`: Dark/light theme system
- `backend/`: OCR and document processing services

## 🔑 Important Patterns

### Authentication Flow
1. `AuthProvider` (`hooks/useAuth.jsx`) manages the global auth state
2. `AuthGate` component (`components/AuthGate.jsx`) handles auth-based routing
3. Session persistence through Supabase with email confirmation

### State Management
- Authentication state via Context API (`AuthContext`)
- Theme preferences with local storage persistence
- Conversation history stored in Supabase

### UI Conventions
- Responsive design with mobile-first approach
- Consistent use of TailwindCSS utility classes
- Animated transitions using Framer Motion
- Component-specific performance tracking via `usePerformance` hook

## 🛠 Development Workflow

1. **Setup**:
```bash
npm install
npm run dev
```

2. **Environment**:
- Requires Supabase credentials in environment variables
- OpenAI/Groq API keys for AI features
- Google Cloud credentials for OCR functionality

3. **Key Files for Common Tasks**:
- Adding UI components: `src/components/`
- API integration: `src/services/`
- Auth logic: `src/hooks/useAuth.jsx`
- Theme changes: `src/hooks/useTheme.jsx`

## 🔌 Integration Points

1. **Supabase**:
- Auth: User management and session handling
- Storage: Document and conversation persistence
- Configuration in `src/supabase.js`

2. **AI Services**:
- OpenAI/Groq integration in `src/services/openai.js`
- Document processing in `backend/ocr_api.py`

## 🎯 Development Guidelines

1. **Code Organization**:
- Components follow atomic design principles
- Hooks for reusable logic
- Service modules for external integrations

2. **State Management**:
- Use Context for global state (auth, theme)
- Component-local state for UI interactions
- Prefer controlled components

3. **Performance**:
- Implement memoization for expensive operations
- Use lazy loading for heavy components
- Monitor renders with useComponentPerformance

## 🚨 Common Pitfalls

1. Ensure proper error handling in auth flows
2. Handle loading states appropriately
3. Validate file types before OCR processing
4. Check theme persistence across sessions
5. Maintain mobile responsiveness