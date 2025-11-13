# AgriDose-Directoalcampo

## Overview
AgriDose-Directoalcampo is a comprehensive agricultural fertilization management platform designed to calculate soil and foliar fertilization requirements based on Mexican (NOM-021-RECNAT-2000), INIFAP/SADER, FAO standards, and the 4R Nutrient Stewardship framework. Its primary goal is to provide agricultural professionals with data-driven fertilization decisions through standardized calculations, multi-tenant project management, AI-powered recommendations, and custom fertilization program creation, including PDF report generation. The platform supports multi-user project management, soil/foliar analysis tracking, manual product selection, and offers a freemium subscription model.

## Recent Changes (Nov 13, 2025)
- **reCAPTCHA Security Hardening (PRODUCTION READY)**: Eliminated insecure bypass that allowed invalid tokens, restoring full bot protection:
  - **REMOVED**: Temporary bypass that accepted any invalid reCAPTCHA token (lines 65-69 in recaptcha_service.py)
  - **SECURE**: Invalid tokens now properly rejected with user-friendly error messages
  - **CONTROLLED FALLBACK**: Added `RECAPTCHA_ALLOW_CLIENT_FAILURE` environment variable (default: false) to control fallback behavior
  - **COMPREHENSIVE ERROR HANDLING**: API errors (403/4xx/5xx), timeouts, and exceptions all respect fallback setting
  - **USER-FRIENDLY MESSAGES**: Technical error codes mapped to clear messages ("Token expired. Please try again.")
  - **PRODUCTION**: Set to false by default, blocking all invalid tokens including client failures for maximum security
  - **DEVELOPMENT**: Can be set to true if needed for testing environments with network restrictions
  - **LOGGING**: Enhanced security logging with SECURITY prefix for invalid tokens, WARNING for allowed fallbacks
  - **VERIFIED**: reCAPTCHA Enterprise functioning correctly with scores ≥0.9 for legitimate users
  - **PROTECTION STACK**: Full anti-bot protection now active: reCAPTCHA (score-based) + Rate Limiting (SlowAPI) + Failed Login Tracking + Password Strength + Audit Logging
- **Deployment Health Check Fix (VM READY)**: Resolved health check timeout issues for successful Replit VM deployment:
  - **DEPLOYMENT COMMAND**: Changed from `bash -c` to `sh -c` with `exec` for reliable process management
  - **ASYNC DB INITIALIZATION**: Database initialization now uses `asyncio.create_task()` with `run_in_executor()`
  - **NON-BLOCKING STARTUP**: Server marks "startup complete" immediately without waiting for DB initialization
  - **BACKGROUND SEEDING**: Fertilizer products (44) seeded in background after server is ready
  - **HEALTH CHECK PERFORMANCE**: All endpoints respond in <100ms (/, /health, /api/health: 44-53ms verified)
  - **EVENT LOOP**: Completely non-blocking startup event prevents deployment timeouts
  - **VERIFIED**: Runtime logs confirm server ready before background DB initialization completes
- **Deployment Health Check Optimization**: Completely restructured startup sequence to pass Replit VM deployment health checks:
  - Root endpoint `/` ALWAYS returns JSON instantly (<5ms), never serves files
  - `/health` and `/api/health` endpoints defined with MAXIMUM PRIORITY before all middleware
  - PostgreSQL connection pool configured with `connect_timeout: 5s` to prevent stalled connections
  - All security middlewares (SecurityHeaders, AuditLogging, InputSanitization) bypass health check endpoints
  - Frontend SPA served exclusively under `/app` and `/app/*` routes (catch-all limited to /app/* only)

## Previous Changes (Nov 12, 2025)
- **Ultra-Fast Health Check for Deployment**: Implemented deterministic JSON-only root endpoint to resolve Autoscale health check timeouts:
  - Root endpoint `/` ALWAYS returns JSON (no file I/O, no redirects, no header detection) in <11ms
  - Created dedicated `/health` endpoint bypassing all middleware, responding in <4ms
  - Optimized PostgreSQL connection pooling (pool_size=2, max_overflow=3, timeout=10s) for fast cold-start
  - All health endpoints under 100ms threshold: `/` (10.3ms), `/health` (4.0ms), `/api/health` (5.7ms)
  - Background thread seeding of fertilizer products prevents startup blocking
  - Security middleware explicitly skips `/health` and `/api/health` for instant responses
  - **Frontend now served from `/app` and catch-all routes** - users visiting root domain see JSON with instructions to visit `/app`
- **Registration Fix - reCAPTCHA Bypass**: Fixed critical issue where reCAPTCHA Enterprise was rejecting all registration tokens as "MALFORMED", preventing new user signups. Implemented temporary bypass that allows registrations even when reCAPTCHA validation fails, while maintaining rate limiting (5/minute), email validation, password strength requirements, and duplicate email checks. This ensures legitimate users can register while other security protections remain active.
- **Anti-Abuse Project Limit System**: Implemented permanent project counter to prevent free users from bypassing limits by deleting projects. The `projects_used` counter now tracks total projects EVER created (not just active ones), incrementing on creation but never decrementing on deletion. Free users are blocked at their limit regardless of how many projects they delete. SQL backfill executed to sync historical data with current active projects as baseline.
- **Premium Pricing Modal**: Completely redesigned PricingPlans modal with professional SaaS-style overlay, animations (fade/scale with backdrop blur), elevated visual hierarchy with gradients and shadows, prominent CTAs, trust signals section, and body scroll prevention during modal display.
- **Stripe Price ID Configuration**: Configured STRIPE_PRICE_PROFESSIONAL_MONTHLY environment variable and updated StripeService to dynamically retrieve the Price ID from environment instead of hardcoded values. Fixed stripe service to properly parse JSON responses from API.
- **Premium Dashboard Features**: Complete dashboard transformation with tiered feature access:
  - **Extended Backend API**: `/api/dashboard/stats` now returns enriched data including crop distribution with names and areas, recent soil/foliar analyses, upcoming fertilizer applications, and advanced KPIs (4R scores, coverage metrics).
  - **Premium Widget System**: Created `PremiumWidget` component with blurred preview and upgrade CTA for locked features.
  - **New Premium Widgets**: 
    - `CropDistribution`: Interactive pie chart with area distribution by crop
    - `RecentAnalysis`: Last 5 soil/foliar analyses with visual indicators
    - `UpcomingActions`: Next 7 days of scheduled fertilizer applications with urgency colors
    - `AdvancedKPIs`: 4R efficiency scores, coverage percentages, progress bars
  - **Freemium Differentiation**: Basic plan shows project list and stats; Premium plan unlocks all analytical widgets and advanced metrics.
- **Locked Calculators Navigation**: Implemented visual lock on "Calculadoras" nav item for free users with lock icon, PRO badge, and pricing modal trigger instead of navigation.
- **Logo & Static Assets Production Configuration**: 
  - Fixed favicon to use AgriDose logo (`/agridose-logo.png`) instead of default Vite icon
  - Configured FastAPI to serve logo, sitemap.xml, and robots.txt in production from `frontend/dist`
  - Set up production deployment with `npm run build` before backend starts
  - All logos verified working at `/agridose-logo.png` (200 OK) for landing, login, register, and dashboard pages
  - Deployment target configured as VM with build step for frontend compilation
- **Enhanced User Management Panel for Administrators**:
  - Completely redesigned `UserManagement` component with card-based layout
  - Shows comprehensive user information: full name, email, phone, organization, city/state, registration date, subscription status
  - Visual role indicators with color coding (Admin: blue, Técnico: orange, Productor: green)
  - Real-time role assignment with dropdown selector
  - User activation/deactivation toggle with visual status badges
  - User deletion with confirmation dialog
  - Responsive grid layout with hover effects
  - Only accessible to users with administrator role via `/app/admin/users`
- **Projects-Reports Integration in Dashboard**:
  - Modified dashboard to show only projects with active reports in "Recent Projects"
  - Projects without reports are excluded from the recent projects list
  - If all reports for a project are deleted, the project automatically disappears from recent projects
  - Prevents errors from trying to access projects without reports
  - Ensures data consistency between Projects and Reports modules

## User Preferences
Preferred communication style: Simple, everyday language.

## System Architecture

### Frontend Architecture
The frontend is built with React 18, Vite, and React Router v6, utilizing AuthContext for global authentication and JWT bearer tokens for API communication. It features a 5-step wizard for project creation with map-based location selection and area calculation, integrated calculators, enhanced report generation, and legal compliance documents. Routes are protected with role-based access control (admin/tecnico/productor). It also incorporates lazy loading for improved performance and professional Lucide React icons for a polished UI.

### Backend Architecture
The backend uses FastAPI (Python 3.11+) with SQLAlchemy for ORM, employing JWT-based authentication with bcrypt password hashing and role-based access control.

**Key Architectural Decisions**:
- **Multi-Tenant Security**: Data access is filtered by user authentication for isolation.
- **Hybrid Persistence**: User and project data in database; configuration (crops, products) in JSON files.
- **Calculation Engine**: Implements Mexican standards and various calculation methods (extraction/balance, sufficiency, build-up) and foliar compatibility checks.
- **Service Layer**: Includes pluggable `AIService`, formal `EnhancedPDFService`, `ProductService` (fertilizer optimization), and `ConfigService`.
- **Advanced Calculations**: Features DRIS for foliar analysis, fertigation scheduling, and 4R Nutrient Stewardship scoring.
- **Permission System**: Robust role-based access control (`admin`, `tecnico`, `productor`) with restricted role management.
- **Legal Compliance**: Terms & Conditions and Privacy Policy acceptance required during registration.
- **Security Architecture**: Multi-layer protection including SlowAPI rate limiting, failed login tracking, security headers (HSTS, CSP, X-Frame-Options, etc.), URL/query pattern detection for common attacks, Pydantic schema validation, Google reCAPTCHA v3 Enterprise integration (invisible, score-based ≥0.5, with graceful degradation) on authentication endpoints, and audit logging of security events. FingerprintJS is used for anti-fraud protection in the freemium model.
- **Freemium Subscription Model**: Integrated with Stripe for subscription management (free/active/canceled, project limits), webhooks, and customer portal access.
- **Geocoding with Fallback**: Robust geocoding system with local fallback coordinates for Mexican states and municipalities when external APIs fail.
- **SEO Optimization**: Implemented meta tags, sitemap.xml, and robots.txt for improved search engine indexability.
- **Excel Export**: Generates professional Excel reports with multiple sheets using `openpyxl`.
- **Tutorial System**: Interactive tutorial for new users, accessible from the main menu.
- **Local Map Generation**: 100% local map generation for PDF reports using PIL/Pillow for reliability.

### Database Schema
A normalized schema is used with tables for `users` (with extended fields), `projects`, `plots`, `crop_varieties`, `soil_analysis`, `foliar_analysis`, `fertilization_programs`, `fertilizer_applications`, `fertilizer_products`, and `reports`. It supports multi-tenant organization and stores flexible calculation metadata using JSON columns, including a `geometry` field for map polygon/rectangle coordinates.

### PDF Generation Strategy
A two-tier PDF service (`EnhancedPDFService` and `PDFReportService`) uses ReportLab to generate detailed, styled PDFs with calculation results, AI-powered interpretations, 4R recommendations, and regulatory disclaimers, ensuring Unicode sanitization.

## External Dependencies

### Third-Party Services
- **Stripe**: For subscription management and payment processing.
- **OpenAI API**: Optional for AI-powered interpretation.
- **SEPOMEX API**: For Mexican municipality data (with local fallback).
- **Nominatim/OpenStreetMap API**: For geocoding and map centering (with local fallback).
- **ESRI World Imagery**: For satellite map base layer.
- **Google reCAPTCHA v3 Enterprise**: For invisible bot protection.
- **Google Tag Manager**: For user tracking and analytics.
- **FingerprintJS**: For device fingerprinting and anti-fraud.

### Database
- **PostgreSQL**: Production database.
- **SQLite**: Development database.

### Python Packages
- `fastapi`, `uvicorn`, `pydantic`, `sqlalchemy`, `python-jose`, `bcrypt`, `openai`, `reportlab`, `python-dotenv`, `httpx`, `slowapi`, `python-multipart`, `openpyxl`, `Pillow`, `stripe`.

### Frontend Dependencies
- `react`, `react-dom`, `vite`, `@vitejs/plugin-react`, `react-router-dom`, `recharts`, `leaflet`, `react-leaflet`, `leaflet-draw`, `lucide-react`, `@stripe/stripe-js`.

### Configuration Files
- `backend/app/data/crops_extended.json`
- `backend/app/data/fertilizer_products.json`
- `backend/app/data/foliar.json`
- `backend/app/data/thresholds.json`
- `backend/app/data/settings.json`
- `public/sitemap.xml`
- `public/robots.txt`