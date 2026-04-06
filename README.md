# GenXAura — Multi-Repository Project

> A modern dating platform for the GenX generation.
> Built with Node.js + Express (backend), Next.js (frontend), React Native/Expo (mobile), Firebase (storage).

---

## Repository Structure

```
genxaura-project/
├── backend/          ← Node.js + Express + MongoDB API
├── frontend/         ← Next.js web application
├── mobile/           ← React Native (Expo) mobile app
├── docker/           ← Docker & docker-compose configs
├── scripts/          ← Automation scripts
├── package.json      ← Root scripts (run all with concurrently)
└── README.md
```

---

## Quick Start (All Services)

### 1. Clone all repositories
```bash
bash scripts/setup.sh
```

### 2. Install all dependencies
```bash
npm run install:all
```

### 3. Configure environment variables
```bash
# Copy example env files
cp backend/.env.example  backend/.env
cp frontend/.env.example frontend/.env
cp mobile/.env.example   mobile/.env

# Then fill in your actual values in each .env
```

### 4. Run everything together
```bash
npm run dev
```

This starts:
- **Backend**  → http://localhost:3000
- **Frontend** → http://localhost:3001
- **Mobile**   → Expo DevTools (scan QR with Expo Go)

---

## Individual Services

### Backend
```bash
cd backend
npm install
npm run dev
```

### Frontend
```bash
cd frontend
npm install
npm run dev
```

### Mobile
```bash
cd mobile
npm install
npx expo start
```

---

## Docker Setup

### Run all services with Docker
```bash
docker-compose -f docker/docker-compose.yml up --build
```

### Run individual service
```bash
docker-compose -f docker/docker-compose.yml up backend
docker-compose -f docker/docker-compose.yml up frontend
```

---

## Environment Variables

| Service  | File              | Key Variables                          |
|----------|-------------------|----------------------------------------|
| Backend  | `backend/.env`    | `MONGODB_URI`, `JWT_SECRET`, `PORT`    |
| Frontend | `frontend/.env`   | `NEXT_PUBLIC_API_URL`, Firebase config |
| Mobile   | `mobile/.env`     | `EXPO_PUBLIC_API_URL`, Firebase config |

---

## Tech Stack

| Layer    | Technology                        |
|----------|-----------------------------------|
| Backend  | Node.js, Express, MongoDB, Mongoose, JWT |
| Frontend | Next.js 14, React, Tailwind CSS   |
| Mobile   | React Native, Expo SDK 52         |
| Storage  | Firebase Storage                  |
| Auth     | Firebase Auth + JWT               |
| Realtime | Socket.io                         |
| Push     | Firebase Cloud Messaging (FCM)    |

---

## Repository Links

| Service  | Repository                                           |
|----------|------------------------------------------------------|
| Backend  | https://github.com/opengenx/genxaura-backend         |
| Frontend | https://github.com/opengenx/genxaura-frontend        |
| Mobile   | https://github.com/opengenx/genxaura-mobile          |

---

## Contributing

1. Fork the relevant repository
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Commit your changes: `git commit -m "feat: add your feature"`
4. Push and open a Pull Request

---

## License

MIT © GenXAura
