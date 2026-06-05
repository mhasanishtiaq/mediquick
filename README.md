# MediQuick — Medicine Order Management App

A professional mobile application built for pharmaceutical sales representatives to manage customer visits, place medicine orders, and track daily sales — all from their phone.

---

## Screenshots

> Add 2–5 screenshots of your app here before pushing to GitHub.
> Drag and drop images into this section on GitHub after uploading.

---

## Features

- **JWT Authentication** — Secure login, registration, and session persistence using JSON Web Tokens
- **Medicine Catalogue** — Browse, search, and filter 50+ medicines across 16 categories with pagination
- **Customer Management** — Full CRUD for registered medical stores with city-wise filtering
- **Order Flow** — Select customer → add medicines → review cart → place order with one tap
- **Order History** — Date-wise order browsing with status tracking (Pending → Confirmed → Dispatched → Delivered)
- **PDF Export** — Generate and share professional order invoices as PDF
- **Daily Summary** — Today's sales, total orders, and progress against a configurable daily target
- **Offline Fallback** — Falls back to local medicine catalogue when server is unreachable
- **Demo Mode** — One-tap offline login for demonstration without a running server

---

## Tech Stack

### Mobile (Flutter)
| Package | Purpose |
|---|---|
| `provider` | State management |
| `dio` | HTTP client with JWT interceptor |
| `shared_preferences` | Token & session storage |
| `pdf` + `share_plus` | Invoice PDF generation and sharing |
| `google_fonts` | Inter typeface |
| `flutter_animate` | UI animations |
| `shimmer` | Loading skeleton cards |

### Backend (Node.js)
| Package | Purpose |
|---|---|
| `express` | REST API framework |
| `mysql2` | MySQL connection pool |
| `jsonwebtoken` | JWT signing and verification |
| `bcryptjs` | Password hashing (bcrypt, 10 rounds) |
| `express-validator` | Request body validation |
| `cors` + `helmet` | Security middleware |
| `morgan` | HTTP request logging |
| `dotenv` | Environment variable management |

### Database
- **MySQL 8.0** — 5 tables: `users`, `medicines`, `categories`, `customers`, `orders`, `order_items`

---

## Architecture

```
mediquick/
├── lib/
│   ├── main.dart                    # App entry, MultiProvider, auth routing
│   ├── models/                      # Dart data models (Medicine, Order, Customer)
│   ├── providers/                   # State management (AuthProvider, OrderProvider, etc.)
│   ├── screens/                     # All UI screens (login, home, orders, medicines, etc.)
│   ├── services/
│   │   └── api_service.dart         # Dio singleton + _AuthInterceptor (attaches JWT)
│   ├── widgets/                     # Reusable widgets (MedicineCard, SkeletonCard, etc.)
│   ├── data/
│   │   └── medicines_data.dart      # 57 local medicines for offline fallback
│   └── utils/
│       ├── app_theme.dart           # Design tokens: colors, gradients, shadows
│       └── pdf_generator.dart       # PDF invoice builder
└── backend/
    ├── server.js                    # Express app, middleware, route mounting
    ├── db.js                        # MySQL connection pool (mysql2/promise)
    ├── middleware/
    │   └── auth.js                  # JWT verification middleware
    ├── routes/
    │   ├── auth.js                  # /api/auth/* (login, register, profile)
    │   ├── medicines.js             # /api/medicines/* (CRUD + search + pagination)
    │   ├── customers.js             # /api/customers/* (CRUD per user)
    │   └── orders.js               # /api/orders/* (place, list, update status)
    ├── db/
    │   └── schema.sql               # Full database schema with indexes
    └── seed_user.js                 # Script to create demo user
```

---

## How JWT Authentication Works

1. User sends email + password to `POST /api/auth/login`
2. Server verifies password with `bcrypt.compare()`
3. On success, server signs a JWT with `jsonwebtoken` (30-day expiry) using `JWT_SECRET`
4. Token is returned to the Flutter app and stored in `SharedPreferences`
5. Every subsequent API request goes through `_AuthInterceptor` which reads the token from storage and attaches `Authorization: Bearer <token>` header
6. On the backend, `middleware/auth.js` verifies the token signature before any protected route handler runs
7. On logout, the token is deleted from local storage

---

## API Endpoints

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| GET | `/health` | — | Server health check |
| POST | `/api/auth/register` | — | Register new user |
| POST | `/api/auth/login` | — | Login, returns JWT |
| GET | `/api/auth/me` | ✓ | Get current user profile |
| PUT | `/api/auth/profile` | ✓ | Update name / daily target |
| PUT | `/api/auth/change-password` | ✓ | Change password |
| GET | `/api/medicines` | ✓ | List medicines (paginated, search, filter) |
| GET | `/api/medicines/low-stock` | ✓ | Medicines below minimum stock level |
| POST | `/api/medicines` | ✓ | Create medicine |
| PUT | `/api/medicines/:id` | ✓ | Update medicine |
| DELETE | `/api/medicines/:id` | ✓ | Delete medicine |
| GET | `/api/customers` | ✓ | List customers (current user) |
| POST | `/api/customers` | ✓ | Create customer |
| PUT | `/api/customers/:id` | ✓ | Update customer |
| DELETE | `/api/customers/:id` | ✓ | Delete customer |
| GET | `/api/orders` | ✓ | List orders (filter by date) |
| POST | `/api/orders` | ✓ | Place new order |
| GET | `/api/orders/:id` | ✓ | Order detail with items |
| PATCH | `/api/orders/:id/status` | ✓ | Update order status |
| DELETE | `/api/orders/:id` | ✓ | Delete order |

---

## Setup & Installation

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Node.js ≥ 18
- MySQL 8.0+

---

### 1. Clone the repository

```bash
git clone https://github.com/mhasanishtiaq/mediquick.git
cd mediquick
```

---

### 2. Database Setup

```bash
mysql -u root -p
```

```sql
CREATE DATABASE mediquick CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EXIT;
```

Run the schema:

```bash
mysql -u root -p mediquick < backend/db/schema.sql
```

---

### 3. Backend Setup

```bash
cd backend
npm install
```

Create `backend/.env`:

```env
PORT=3000
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=mediquick
JWT_SECRET=your_strong_secret_key
```

Seed the demo user:

```bash
node seed_user.js
```

Start the server:

```bash
node server.js
# or for development with auto-reload:
npm run dev
```

Server runs at `http://localhost:3000`

---

### 4. Flutter App Setup

```bash
cd ..   # back to project root
flutter pub get
```

**Android Emulator** (uses `10.0.2.2` automatically):
```bash
flutter run
```

**Physical Device** (replace with your PC's local IP):
```bash
flutter run --dart-define=API_URL=http://192.168.x.x:3000
```

Find your PC's IP on Windows:
```powershell
ipconfig | Select-String "IPv4"
```

> Make sure your phone and PC are on the **same WiFi network** and port 3000 is allowed through Windows Firewall.

---

### 5. Demo Login (no server required)

On the login screen, tap **"Demo Login"** to run the app with offline sample data — no backend or database needed.

---

## Demo Credentials

| Field | Value |
|---|---|
| Email | `hasan@gmail.com` |
| Password | `123456` |

*(Created by running `node backend/seed_user.js`)*

---

## Design System

| Token | Value |
|---|---|
| Header Gradient | `#0D1F3C` → `#1652C8` → `#06B6D4` |
| Background | `#F1F5F9` |
| Card border | `#E2E8F0` |
| Error | `#EF4444` |
| Success | `#10B981` |
| Font | Inter (Google Fonts) |

---

## Developer

**Muhammad Hasan Ishtiaq**
BS Software Engineering

Topic: *JWT Authentication & Authorization*
