# GenXAura — Architecture & Repository Strategy

---

## Monorepo vs Multi-Repo

### What we use: Multi-Repo

Each service lives in its own GitHub repository. A root `genxaura-project/` folder ties them together locally for development.

```
genxaura-project/           ← Local root (NOT a git repo itself)
├── backend/                ← git clone opengenx/genxaura-backend
├── frontend/               ← git clone opengenx/genxaura-frontend
├── mobile/                 ← git clone opengenx/genxaura-mobile
├── docker/                 ← Shared docker configs
└── scripts/                ← Automation scripts
```

---

## Monorepo vs Multi-Repo Comparison

| Factor                   | Monorepo                         | Multi-Repo (our choice)             |
|--------------------------|----------------------------------|--------------------------------------|
| **Code sharing**         | Easy — shared packages           | Requires npm packages or copy        |
| **CI/CD**                | Complex — must scope pipelines   | Simple — each repo has own CI        |
| **Team autonomy**        | Harder — shared PRs              | Better — independent deployments     |
| **Access control**       | All-or-nothing                   | Per-repo permissions                 |
| **Versioning**           | Unified                          | Independent semver per service       |
| **Tooling**              | Nx / Turborepo needed            | Standard npm/git                     |
| **Onboarding**           | One clone, one setup             | Multiple clones                      |
| **Best for**             | Tightly coupled services         | Independent services + teams         |

### When to use Monorepo
- Shared types/utilities across multiple services
- Small team working on everything together
- You want atomic commits across services
- Using Nx or Turborepo for build orchestration

### When to use Multi-Repo (GenXAura)
- Backend, frontend, mobile deployed independently
- Different release cadences (mobile app store vs API)
- Different teams own different services
- Mobile app has its own versioning / app store releases

---

## Service Architecture

```
                    ┌─────────────────────────────────┐
                    │           Clients                │
                    │  Mobile App    Web Frontend      │
                    │  (Expo/RN)     (Next.js)         │
                    └──────┬──────────────┬────────────┘
                           │  REST + WS   │
                    ┌──────▼──────────────▼────────────┐
                    │         Backend API               │
                    │     Node.js + Express             │
                    │  REST /api/v1  ·  WebSocket       │
                    └──────┬──────────────┬────────────┘
                           │              │
              ┌────────────▼──┐    ┌──────▼──────────┐
              │   MongoDB     │    │  Firebase        │
              │  (primary DB) │    │  Auth + Storage  │
              │               │    │  + FCM Push      │
              └───────────────┘    └─────────────────┘
```

---

## Port Allocation

| Service          | Port  |
|------------------|-------|
| Backend API      | 3000  |
| Frontend (Web)   | 3001  |
| Mobile (Expo)    | 8081  |
| MongoDB          | 27017 |
| Mongo Express UI | 8081  |

---

## CI/CD Strategy

Each repository has its own GitHub Actions workflow:

### Backend (`opengenx/genxaura-backend`)
```
Push to main → Run tests → Build Docker image → Deploy to server
```

### Frontend (`opengenx/genxaura-frontend`)
```
Push to main → Run tests → Build Next.js → Deploy to Vercel / server
```

### Mobile (`opengenx/genxaura-mobile`)
```
Push to main → Run tests → EAS Build → Submit to App Store / Play Store
```

---

## Environment Promotion

```
Local Dev  →  Staging  →  Production
localhost     .staging.    .com
              genxaura.com genxaura.com
```

Each environment has its own:
- MongoDB database
- Firebase project
- JWT secrets
- API URL

---

## Docker Production Setup

```
Nginx (reverse proxy)
  ├── / → frontend:3001
  ├── /api → backend:3000
  └── /admin → admin:3002

Services:
  ├── genxaura_backend   (Node.js container)
  ├── genxaura_frontend  (Next.js container)
  ├── genxaura_mongo     (MongoDB container)
  └── genxaura_mongo_ui  (Mongo Express — dev profile only)
```

---

## Scalability Path

1. **Now:** Single server, docker-compose
2. **Growth:** Separate servers per service, managed MongoDB (Atlas)
3. **Scale:** Kubernetes, horizontal pod autoscaling, CDN for static assets
4. **Enterprise:** Microservices split (auth, swipe, chat, notifications as separate services)
