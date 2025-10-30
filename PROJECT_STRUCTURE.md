# Judicial GPT - Project Structure

## 📁 Folder Organization

```
src/
├── components/              # React components
│   ├── auth/               # Authentication components
│   │   ├── AuthScreen.jsx
│   │   ├── LoginForm.jsx
│   │   └── SignupForm.jsx
│   │
│   ├── chat/               # Chat-related components
│   │   ├── ChatView.jsx           # Main chat interface
│   │   ├── ChatHeader.jsx         # Chat header with title
│   │   ├── ChatInput.jsx          # Message input area
│   │   ├── MessageList.jsx        # List of messages
│   │   ├── Message.jsx            # Individual message component
│   │   ├── MessageActions.jsx     # Copy, edit, regenerate buttons
│   │   ├── ResponseHistory.jsx    # Version navigation
│   │   └── TypingAnimation.jsx    # Typing effect
│   │
│   ├── sidebar/            # Sidebar components
│   │   ├── ChatSidebar.jsx        # Main sidebar
│   │   ├── ConversationList.jsx   # List of conversations
│   │   ├── ConversationItem.jsx   # Single conversation
│   │   └── SidebarHeader.jsx      # Sidebar header
│   │
│   ├── modals/             # Modal dialogs
│   │   ├── ProfileModal.jsx       # User profile settings
│   │   ├── PreferencesModal.jsx   # Theme preferences
│   │   └── DeleteConfirmModal.jsx # Confirmation dialogs
│   │
│   ├── ui/                 # Reusable UI components
│   │   ├── Avatar.jsx             # User avatar
│   │   ├── Button.jsx             # Custom button
│   │   ├── Input.jsx              # Custom input
│   │   ├── Notification.jsx       # Toast notifications
│   │   └── LoadingSpinner.jsx     # Loading indicator
│   │
│   └── layout/             # Layout components
│       ├── MainLayout.jsx         # Main app layout
│       └── EmptyState.jsx         # Empty conversation state
│
├── hooks/                  # Custom React hooks
│   ├── useAuth.jsx                # Authentication logic
│   ├── useTheme.jsx               # Theme management
│   ├── useConversations.jsx       # Conversation CRUD
│   ├── useMessages.jsx            # Message operations
│   ├── useMessageVersions.jsx     # Version history logic
│   ├── useFileUpload.jsx          # File upload handling
│   ├── useVoiceRecording.jsx      # Voice recording
│   ├── usePerformance.jsx         # Performance monitoring
│   └── useNotification.jsx        # Notification system
│
├── services/               # External service integrations
│   ├── ai/                        # AI service
│   │   ├── openai.js              # Groq API integration
│   │   └── prompts.js             # System prompts
│   │
│   ├── database/                  # Database operations
│   │   ├── conversations.js       # Conversation queries
│   │   ├── messages.js            # Message queries
│   │   └── users.js               # User queries
│   │
│   ├── storage/                   # File storage
│   │   ├── fileUpload.js          # File upload logic
│   │   └── imageProcessing.js     # Image handling
│   │
│   └── ocr/                       # OCR service
│       └── ocrService.js          # OCR API calls
│
├── utils/                  # Utility functions
│   ├── formatting.js              # Text formatting
│   ├── validation.js              # Input validation
│   ├── constants.js               # App constants
│   ├── helpers.js                 # Helper functions
│   └── dateTime.js                # Date/time utilities
│
├── contexts/               # React contexts
│   ├── AuthContext.jsx            # Auth state provider
│   ├── ThemeContext.jsx           # Theme state provider
│   └── NotificationContext.jsx    # Notification provider
│
├── config/                 # Configuration files
│   ├── supabase.js                # Supabase config
│   └── env.js                     # Environment variables
│
├── styles/                 # Global styles
│   └── index.css                  # Tailwind + custom CSS
│
├── App.jsx                 # Main app component
└── main.jsx                # App entry point
```

## 📝 File Naming Conventions

### Components
- **PascalCase** for component files: `ChatView.jsx`, `MessageList.jsx`
- **index.js** for barrel exports in folders

### Hooks
- **camelCase** with `use` prefix: `useAuth.jsx`, `useMessages.jsx`

### Services
- **camelCase** for service files: `openai.js`, `conversations.js`

### Utils
- **camelCase** for utility files: `formatting.js`, `validation.js`

## 🎯 Component Responsibilities

### Auth Components
- `AuthScreen.jsx` - Main auth container
- `LoginForm.jsx` - Login form with validation
- `SignupForm.jsx` - Signup form with validation

### Chat Components
- `ChatView.jsx` - Main chat interface container
- `ChatHeader.jsx` - Header with conversation title and actions
- `ChatInput.jsx` - Message input with file upload and voice
- `MessageList.jsx` - Scrollable message container
- `Message.jsx` - Individual message bubble
- `MessageActions.jsx` - Action buttons (copy, edit, like, etc.)
- `ResponseHistory.jsx` - Version navigation arrows
- `TypingAnimation.jsx` - Animated typing effect

### Sidebar Components
- `ChatSidebar.jsx` - Sidebar container with resize
- `ConversationList.jsx` - List of all conversations
- `ConversationItem.jsx` - Single conversation with actions
- `SidebarHeader.jsx` - User profile and new chat button

### Modal Components
- `ProfileModal.jsx` - User profile editing
- `PreferencesModal.jsx` - Theme and settings
- `DeleteConfirmModal.jsx` - Confirmation dialogs

### UI Components
- `Avatar.jsx` - User avatar with fallback
- `Button.jsx` - Styled button component
- `Input.jsx` - Styled input component
- `Notification.jsx` - Toast notification
- `LoadingSpinner.jsx` - Loading indicator

## 🔧 Service Responsibilities

### AI Service
- `openai.js` - Groq API integration, streaming responses
- `prompts.js` - System prompts and templates

### Database Service
- `conversations.js` - CRUD for conversations
- `messages.js` - CRUD for messages
- `users.js` - User profile operations

### Storage Service
- `fileUpload.js` - File upload to Supabase storage
- `imageProcessing.js` - Image compression and validation

### OCR Service
- `ocrService.js` - OCR API integration

## 🪝 Hook Responsibilities

### Core Hooks
- `useAuth.jsx` - Authentication state and methods
- `useTheme.jsx` - Theme state and toggle
- `useNotification.jsx` - Show/hide notifications

### Feature Hooks
- `useConversations.jsx` - Conversation CRUD operations
- `useMessages.jsx` - Message CRUD operations
- `useMessageVersions.jsx` - Version history management
- `useFileUpload.jsx` - File upload logic
- `useVoiceRecording.jsx` - Voice recording logic
- `usePerformance.jsx` - Performance monitoring

## 🛠️ Utility Responsibilities

### Formatting
- `formatting.js` - Text formatting, markdown, time formatting

### Validation
- `validation.js` - Input validation, email, password strength

### Constants
- `constants.js` - App-wide constants, API endpoints, limits

### Helpers
- `helpers.js` - General helper functions

### DateTime
- `dateTime.js` - Date/time formatting and calculations

## 🌐 Context Responsibilities

### AuthContext
- Provides: `user`, `session`, `login`, `logout`, `signup`

### ThemeContext
- Provides: `theme`, `toggleTheme`, `setTheme`

### NotificationContext
- Provides: `showNotification`, `hideNotification`

## 📦 Benefits of This Structure

✅ **Separation of Concerns** - Each file has a single responsibility  
✅ **Easy to Navigate** - Clear folder structure  
✅ **Scalable** - Easy to add new features  
✅ **Testable** - Components and hooks can be tested independently  
✅ **Reusable** - UI components can be used anywhere  
✅ **Maintainable** - Easy to find and fix bugs  
✅ **Professional** - Industry-standard organization  

## 🚀 Migration Strategy

1. Create folder structure
2. Extract components from App.jsx
3. Create service files
4. Create utility files
5. Create custom hooks
6. Update imports
7. Test functionality
8. Remove old code
