# API
- GET /health: 200 {"status":"ok"}
- GET /health/ready: 200, or 503 if a dependency is down; {"database":"ok|down","redis":"ok|down"}
- POST /auth/register {email, username, display_name, password}
- POST /auth/login {email, password}
- POST /auth/refresh {refresh_token} (single use)
- POST /auth/logout, GET /me, PATCH /me {username, display_name} (Bearer token)

Access tokens last 15 minutes, refresh tokens 30 days. Login and register allow 10 requests per minute per IP.
