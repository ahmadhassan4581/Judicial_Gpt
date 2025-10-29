# User Message Version History - Complete Guide

## Overview
This feature allows users to edit their questions and navigate through different versions of both their questions and the corresponding AI responses. Each edit creates a new version that is saved to the database and persists across sessions.

## Features

### 1. Edit User Messages
- Click the **Edit** button on any user message
- Modify your question
- Click **Save & Regenerate**
- New AI response generated based on edited question
- Both question and response versions saved

### 2. Navigate Message Versions
- **Arrow buttons** appear beside the Edit button
- **< >** buttons to navigate between question versions
- **Counter** shows current version (e.g., "2/3")
- Each question version shows its corresponding AI response

### 3. Database Persistence
- All versions saved to database
- Survives page refresh
- Available after re-login
- Syncs across devices

## User Interface

### User Message Actions
```
[📋 Copy] [✏️ Edit] [<] 2/3 [>]
                     ↑_______↑
                  Version Navigation
```

### Flow Example

**Original Message:**
```
User: "What is the law?"
AI: "The law is a system of rules..."
```

**After Edit:**
```
User clicks Edit → Changes to "What is constitutional law?"
→ Clicks Save & Regenerate
→ New response generated
→ Navigation appears: [<] 2/2 [>]
```

**Navigation:**
```
Click [<] → Shows version 1/2:
  User: "What is the law?"
  AI: "The law is a system of rules..."

Click [>] → Shows version 2/2:
  User: "What is constitutional law?"
  AI: "Constitutional law is..."
```

## How It Works

### Database Structure

**User Message:**
```javascript
{
  id: "user-msg-123",
  role: "user",
  content: "What is constitutional law?",  // Latest version
  response_versions: [
    "What is the law?",
    "What is constitutional law?"
  ]
}
```

**Assistant Message:**
```javascript
{
  id: "assistant-msg-456",
  role: "assistant",
  content: "Constitutional law is...",  // Latest response
  response_versions: [
    "The law is a system of rules...",
    "Constitutional law is..."
  ]
}
```

### Version Tracking

1. **Initial Message:**
   - User sends: "What is the law?"
   - Stored as first version
   - No navigation buttons (only 1 version)

2. **First Edit:**
   - User edits to: "What is constitutional law?"
   - Versions array: `["What is the law?", "What is constitutional law?"]`
   - Navigation appears: `[<] 2/2 [>]`
   - New AI response generated and saved

3. **Second Edit:**
   - User edits to: "Explain constitutional law in detail"
   - Versions array: `["What is the law?", "What is constitutional law?", "Explain constitutional law in detail"]`
   - Navigation shows: `[<] 3/3 [>]`
   - New AI response generated and saved

### Navigation Behavior

- **Latest version shown by default**
- **< button:** Go to previous version (disabled at version 1)
- **> button:** Go to next version (disabled at latest)
- **Counter:** Shows current position (e.g., "2/3")
- **Corresponding response:** AI response updates to match question version

## Technical Implementation

### State Management

```javascript
// Track user message versions
const [userMessageHistory, setUserMessageHistory] = useState({});
const [currentUserMessageIndex, setCurrentUserMessageIndex] = useState({});

// Track assistant response versions
const [responseHistory, setResponseHistory] = useState({});
const [currentResponseIndex, setCurrentResponseIndex] = useState({});
```

### Version Storage

**On Edit:**
```javascript
// Add new version to user message
const updatedUserVersions = [...existingVersions, newContent];

// Save to database
await db.updateMessage(messageId, {
  content: newContent,
  response_versions: updatedUserVersions,
});

// Generate new AI response
const newResponse = await generateAssistantReply(...);

// Save assistant response with version
await db.updateMessage(assistantMessageId, {
  content: newResponse,
  response_versions: [newResponse],
});
```

### Version Display

```javascript
// Get current version for user message
const userMessageVersions = userMessageHistory[m.id] || [m.content];
const currentUserVersion = currentUserMessageIndex[m.id] || 0;
const displayUserContent = userMessageVersions[currentUserVersion];

// Get corresponding assistant response
const messageResponses = responseHistory[assistantId] || [assistant.content];
const currentResponseVersion = currentResponseIndex[assistantId] || 0;
const displayContent = messageResponses[currentResponseVersion];
```

## Database Setup

### SQL Update Required

Run this in Supabase SQL Editor (if not already done):

```sql
-- Add response_versions column to messages table
ALTER TABLE public.messages 
ADD COLUMN IF NOT EXISTS response_versions JSONB DEFAULT '[]'::jsonb;

-- Create index for performance
CREATE INDEX IF NOT EXISTS idx_messages_response_versions 
ON public.messages USING GIN (response_versions);

-- Migrate existing messages
UPDATE public.messages 
SET response_versions = jsonb_build_array(content)
WHERE response_versions IS NULL OR response_versions = '[]'::jsonb;
```

## Testing Checklist

- [ ] Edit a user message
- [ ] Verify new response generated
- [ ] Check navigation buttons appear ([<] 2/2 [>])
- [ ] Navigate to previous version
- [ ] Verify question and response both change
- [ ] Navigate to next version
- [ ] Refresh page
- [ ] Verify versions persist
- [ ] Log out and log back in
- [ ] Verify versions still available
- [ ] Edit message again
- [ ] Verify counter increases (2/2 → 3/3)

## Comparison: Edit vs Regenerate

### Edit (User Message)
- **What:** Change the user's question
- **Result:** New question version + new AI response
- **Navigation:** Beside Edit button
- **Versions:** Both question and response saved
- **Use Case:** Refine or change your question

### Regenerate (Assistant Response)
- **What:** Generate new response to same question
- **Result:** Multiple AI responses to same question
- **Navigation:** After Dislike button
- **Versions:** Only response versions saved
- **Use Case:** Get alternative answers

## Console Output

**On Page Load:**
```
✅ Loaded 2 user message versions for msg-123
✅ Loaded 2 assistant versions for msg-456
```

**On Edit:**
```
🔄 Editing user message msg-123
📝 Updated user versions: ["Original", "Edited"]
✅ Generated new response
✅ Saved 2 versions to database
```

## Benefits

✅ **Complete conversation history** - Never lose context  
✅ **Experiment with questions** - Try different phrasings  
✅ **Compare responses** - See how question changes affect answers  
✅ **Persistent storage** - All versions saved permanently  
✅ **Easy navigation** - Simple arrow buttons  
✅ **Synchronized** - Question and response versions linked  

## Troubleshooting

### Navigation buttons don't appear
- Check if `response_versions` column exists in database
- Verify SQL migration completed
- Check browser console for errors

### Versions not persisting
- Verify database update successful
- Check Supabase logs
- Ensure RLS policies allow updates

### Wrong version displayed
- Hard refresh (Ctrl+Shift+R)
- Check console for version loading messages
- Verify database contains correct versions

## Summary

This feature provides a complete version history for conversations, allowing users to:
- Edit their questions and get new responses
- Navigate through all question versions
- See corresponding AI responses for each version
- Maintain full conversation history across sessions

All versions are permanently stored in the database and accessible through intuitive arrow navigation buttons.
