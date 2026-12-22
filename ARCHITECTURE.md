# Architecture
Modular monolith (FastAPI) with PostgreSQL and Redis behind Nginx. Each feature gets its own backend module and Flutter `features/` folder, added when implemented.

## Risks
- Fan-out across several API instances needs Redis pub/sub (Phase 3).
- Push depends on Firebase, which may be restricted for users in Iran (Phase 6).
- Calls and E2EE need established libraries and review (Phase 7).

## Accounts
Email sign-up (phone needs an SMS provider, later). Argon2 passwords, short JWT bound to a revocable session, rotating refresh tokens stored as hashes.
