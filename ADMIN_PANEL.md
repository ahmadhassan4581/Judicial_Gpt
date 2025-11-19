# Admin Panel Documentation

## Overview
The Admin Panel provides administrative access to monitor and manage the Judicial GPT application. It features a secure login system and a comprehensive dashboard with real-time statistics.

## Features

### 1. **Admin Login**
- Secure authentication system with test credentials
- Modern, responsive UI with gradient design
- Password visibility toggle
- Error handling and validation

### 2. **Admin Dashboard**
- **Real-time Statistics**:
  - Total Users count
  - Total Conversations
  - Total Messages
  - Active Users (last 24 hours)

- **Recent Activity Feed**:
  - Latest conversations
  - User information
  - Timestamp tracking

- **System Status Monitor**:
  - Database health
  - API Service status
  - Authentication system status
  - Storage status

- **Quick Actions**:
  - View All Users
  - System Settings
  - Export Data

## Access Information

### Test Credentials
```
Username: admin
Password: admin123
```

### How to Access

#### Option 1: From Main Login Page
1. Go to the main application login page
2. Click the **"Admin Portal"** button at the bottom of the login form
3. Enter the admin credentials
4. Access the dashboard

#### Option 2: Direct URL
1. Navigate to `http://localhost:5173/admin.html` (development)
2. Or `https://yourdomain.com/admin.html` (production)
3. Enter the admin credentials

## Development

### File Structure
```
src/
├── components/
│   └── admin/
│       ├── AdminLogin.jsx      # Admin login page
│       └── AdminDashboard.jsx  # Admin dashboard with stats
├── AdminApp.jsx                # Admin routing component
└── admin.jsx                   # Admin entry point

admin.html                      # Admin HTML entry point
```

### Running the Admin Panel

**Development Mode:**
```bash
npm run dev
```
Then navigate to:
- Main app: `http://localhost:5173/`
- Admin panel: `http://localhost:5173/admin.html`

**Build for Production:**
```bash
npm run build
```

### Technology Stack
- **React** - UI framework
- **Framer Motion** - Animations
- **Lucide React** - Icons
- **TailwindCSS** - Styling
- **Supabase** - Backend database for real-time statistics

### Database Integration
The admin panel fetches real data from your Supabase database:
- **Tables Used**:
  - `user_profiles` - User information and statistics
  - `conversations` - Conversation data
  - `messages` - Message counts and history

- **Real-time Updates**: Dashboard auto-refreshes every 30 seconds
- **Manual Refresh**: Click the refresh button in the header
- **Error Handling**: Displays errors if database connection fails

## Security Features

### Authentication
- Session-based authentication using localStorage
- Credential validation
- Auto-redirect for authenticated users
- Secure logout functionality

### Access Control
- Separate entry point from main application
- Admin-only routes
- Session verification on page load

## Customization

### Changing Admin Credentials
Edit the credentials in `src/components/admin/AdminLogin.jsx`:

```javascript
const ADMIN_CREDENTIALS = {
  username: "your-username",
  password: "your-password"
};
```

**⚠️ Important**: For production, implement proper backend authentication with:
- Encrypted password storage
- JWT tokens
- Role-based access control
- Multi-factor authentication

### Adding New Features
The dashboard is modular and can be extended with:
- User management (CRUD operations)
- Content moderation tools
- Analytics and reporting
- System configuration
- Backup and restore functionality

## Production Deployment

### Security Recommendations
1. **Replace test credentials** with secure backend authentication
2. **Enable HTTPS** for all admin routes
3. **Implement rate limiting** on login attempts
4. **Add audit logging** for admin actions
5. **Use environment variables** for sensitive configuration
6. **Enable IP whitelisting** for admin access
7. **Implement RBAC** (Role-Based Access Control)

### Build Configuration
The admin panel is built as a separate bundle using Vite's multi-page configuration. This ensures:
- Separate code splitting
- Optimized bundle size
- Independent deployment
- Better security isolation

## Troubleshooting

### Cannot Access Admin Panel
1. Verify the dev server is running: `npm run dev`
2. Check the URL: `http://localhost:5173/admin.html`
3. Clear browser cache and localStorage
4. Check browser console for errors

### Authentication Issues
1. Verify credentials match those in `AdminLogin.jsx`
2. Clear localStorage: `localStorage.clear()`
3. Check browser console for authentication errors

### Dashboard Not Loading Data
1. **Verify Supabase connection** in `.env.local`:
   ```
   VITE_SUPABASE_URL=your_supabase_url
   VITE_SUPABASE_ANON_KEY=your_anon_key
   ```

2. **Check database tables exist**:
   - `user_profiles`
   - `conversations`
   - `messages`

3. **RLS Policies (Important)**:
   The admin panel uses the anon key, so RLS policies must allow read access.
   
   If data is not showing, you may need to adjust RLS policies:
   
   ```sql
   -- Allow anonymous reads for admin dashboard (use with caution)
   CREATE POLICY "Enable read access for authenticated and anon users"
   ON user_profiles FOR SELECT
   USING (true);
   
   CREATE POLICY "Enable read access for authenticated and anon users"
   ON conversations FOR SELECT
   USING (true);
   
   CREATE POLICY "Enable read access for authenticated and anon users"
   ON messages FOR SELECT
   USING (true);
   ```
   
   **⚠️ Security Note**: The above policies allow public read access. 
   For production, use a service role key or create a backend API endpoint 
   that the admin panel calls with proper authentication.

4. **Check browser console** for error messages
5. **Verify network tab** for failed API requests
6. **Click the Refresh button** in the admin panel header

## Future Enhancements

### Planned Features
- [ ] User management interface
- [ ] Real-time updates using Supabase subscriptions
- [ ] Advanced analytics and charts
- [ ] Export reports (PDF/CSV)
- [ ] System configuration panel
- [ ] Email notification settings
- [ ] Backup and restore tools
- [ ] API rate limit monitoring
- [ ] Security audit logs
- [ ] Multi-admin support with roles

## Support
For issues or questions about the admin panel, please refer to the main project documentation or contact the development team.

---

**Last Updated**: November 2024  
**Version**: 1.0.0
