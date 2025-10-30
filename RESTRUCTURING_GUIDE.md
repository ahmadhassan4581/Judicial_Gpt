# Project Restructuring Guide

## 🎯 Overview

This guide explains the new professional project structure for Judicial GPT. The codebase has been reorganized into a modular, scalable architecture following industry best practices.

## 📁 New Folder Structure

```
src/
├── components/          # All React components
│   ├── auth/           # Authentication UI
│   ├── chat/           # Chat interface components
│   ├── sidebar/        # Sidebar components
│   ├── modals/         # Modal dialogs
│   ├── ui/             # Reusable UI components
│   └── layout/         # Layout components
│
├── hooks/              # Custom React hooks
│   ├── useAuth.jsx
│   ├── useConversations.jsx
│   ├── useMessages.jsx
│   └── useMessageVersions.jsx
│
├── services/           # External service integrations
│   ├── ai/            # AI service (Groq API)
│   ├── database/      # Database operations
│   ├── storage/       # File storage
│   └── ocr/           # OCR service
│
├── utils/              # Utility functions
│   ├── constants.js   # App constants
│   ├── formatting.js  # Text/date formatting
│   ├── validation.js  # Input validation
│   └── helpers.js     # Helper functions
│
├── contexts/           # React contexts
│   ├── AuthContext.jsx
│   └── ThemeContext.jsx
│
├── config/             # Configuration
│   └── supabase.js
│
├── App.jsx             # Main app component
└── main.jsx            # Entry point
```

## ✅ Files Created

### Utilities (Complete)
- ✅ `src/utils/constants.js` - All app constants
- ✅ `src/utils/formatting.js` - Formatting functions
- ✅ `src/utils/validation.js` - Validation functions

### Services (Complete)
- ✅ `src/services/database/conversations.js` - Conversation CRUD
- ✅ `src/services/database/messages.js` - Message CRUD
- ✅ `src/services/ai/prompts.js` - AI system prompts

### Components (Partial)
- ✅ `src/components/chat/ResponseHistory.jsx` - Version navigation
- ✅ `src/components/ui/Avatar.jsx` - User avatar
- ✅ `src/components/ui/Notification.jsx` - Toast notifications

### Documentation
- ✅ `PROJECT_STRUCTURE.md` - Complete structure overview
- ✅ `RESTRUCTURING_GUIDE.md` - This file

## 🔄 Migration Status

### Phase 1: Foundation (COMPLETE)
- [x] Create folder structure
- [x] Create utility files
- [x] Create service files
- [x] Create basic UI components
- [x] Create documentation

### Phase 2: Components (IN PROGRESS)
- [ ] Extract chat components
- [ ] Extract sidebar components
- [ ] Extract modal components
- [ ] Extract layout components

### Phase 3: Hooks (PENDING)
- [ ] Create useConversations hook
- [ ] Create useMessages hook
- [ ] Create useMessageVersions hook
- [ ] Create useFileUpload hook
- [ ] Create useVoiceRecording hook

### Phase 4: Integration (PENDING)
- [ ] Update App.jsx to use new structure
- [ ] Update imports throughout
- [ ] Test all functionality
- [ ] Remove old code

## 📝 How to Use New Structure

### Importing Constants
```javascript
// Old way
const MAX_FILE_SIZE = 10 * 1024 * 1024;

// New way
import { FILE_LIMITS } from './utils/constants';
const maxSize = FILE_LIMITS.MAX_FILE_SIZE;
```

### Importing Utilities
```javascript
// Old way
const formatMs = (ms) => Math.floor(ms / 1000) + 's';

// New way
import { formatMs } from './utils/formatting';
const formatted = formatMs(2500); // "2s"
```

### Importing Services
```javascript
// Old way
const { data } = await db.supabase.from('conversations')...

// New way
import { fetchConversations } from './services/database/conversations';
const conversations = await fetchConversations(userId);
```

### Importing Components
```javascript
// Old way
// Component defined in same file

// New way
import Avatar from './components/ui/Avatar';
import ResponseHistory from './components/chat/ResponseHistory';
```

## 🎯 Benefits

### 1. **Separation of Concerns**
Each file has a single, clear responsibility:
- `constants.js` - Only constants
- `formatting.js` - Only formatting functions
- `conversations.js` - Only conversation database operations

### 2. **Easy to Navigate**
Clear folder structure makes it easy to find files:
- Need a UI component? → `components/ui/`
- Need formatting? → `utils/formatting.js`
- Need database operations? → `services/database/`

### 3. **Reusability**
Components and utilities can be easily reused:
```javascript
// Use Avatar anywhere
import Avatar from './components/ui/Avatar';

// Use validation anywhere
import { isValidEmail } from './utils/validation';
```

### 4. **Testability**
Each module can be tested independently:
```javascript
// Test formatting.js
import { formatMs } from './utils/formatting';
expect(formatMs(2500)).toBe('2s');

// Test validation.js
import { isValidEmail } from './utils/validation';
expect(isValidEmail('test@example.com')).toBe(true);
```

### 5. **Scalability**
Easy to add new features:
- New component? → Add to appropriate folder
- New utility? → Add to utils folder
- New service? → Add to services folder

### 6. **Maintainability**
Easier to maintain and debug:
- Bug in formatting? → Check `utils/formatting.js`
- Bug in database? → Check `services/database/`
- Bug in UI? → Check `components/`

## 📚 File Naming Conventions

### Components
- **PascalCase**: `Avatar.jsx`, `ChatView.jsx`, `MessageList.jsx`
- **Descriptive names**: Name describes what it does

### Hooks
- **camelCase with `use` prefix**: `useAuth.jsx`, `useMessages.jsx`
- **Descriptive names**: Name describes what it provides

### Services
- **camelCase**: `conversations.js`, `messages.js`, `openai.js`
- **Plural for collections**: `conversations.js` not `conversation.js`

### Utils
- **camelCase**: `formatting.js`, `validation.js`, `constants.js`
- **Descriptive names**: Name describes category of functions

## 🔧 Next Steps

### For Developers

1. **Familiarize with new structure**
   - Read `PROJECT_STRUCTURE.md`
   - Explore created files
   - Understand folder organization

2. **Start using new utilities**
   - Import from `utils/` instead of defining inline
   - Use constants from `constants.js`
   - Use formatting from `formatting.js`

3. **Create new components**
   - Follow existing patterns
   - Place in appropriate folder
   - Export from index.js if needed

4. **Update existing code**
   - Gradually migrate to new structure
   - Update imports
   - Test thoroughly

### For Project Continuation

The restructuring is **partially complete**. To finish:

1. **Extract remaining components** from App.jsx
2. **Create custom hooks** for business logic
3. **Update App.jsx** to use new components
4. **Test everything** works correctly
5. **Remove old code** once migration is complete

## 📖 Examples

### Example 1: Using Validation
```javascript
import { validateImageFile } from './utils/validation';

const handleFileUpload = (file) => {
  const { valid, message } = validateImageFile(file);
  
  if (!valid) {
    showNotification(message, 'error');
    return;
  }
  
  // Process file...
};
```

### Example 2: Using Database Service
```javascript
import { createConversation, fetchConversations } from './services/database/conversations';

const handleNewChat = async (userId) => {
  const newConv = await createConversation(userId, 'New Chat');
  const allConvs = await fetchConversations(userId);
  setConversations(allConvs);
};
```

### Example 3: Using Constants
```javascript
import { MESSAGE_CONFIG, ERROR_MESSAGES } from './utils/constants';

const typingDelay = MESSAGE_CONFIG.TYPING_ANIMATION_DELAY;
const errorMsg = ERROR_MESSAGES.MESSAGE_SEND_FAILED;
```

### Example 4: Using Components
```javascript
import Avatar from './components/ui/Avatar';
import ResponseHistory from './components/chat/ResponseHistory';
import Notification from './components/ui/Notification';

function MyComponent() {
  return (
    <>
      <Avatar src={avatarUrl} initials="JD" />
      <ResponseHistory 
        responses={versions} 
        currentResponseIndex={index}
        onResponseChange={handleChange}
      />
      <Notification message="Success!" type="success" />
    </>
  );
}
```

## 🚀 Conclusion

This new structure provides:
- ✅ Professional organization
- ✅ Better code quality
- ✅ Easier maintenance
- ✅ Improved scalability
- ✅ Industry-standard practices

The foundation is now in place. Continue building on this structure for a clean, maintainable codebase!
