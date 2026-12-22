# Deployment (Linux)
Not production ready: no HTTPS. For a private test server, install Docker Engine with the Compose plugin, create `.env` (`cp .env.example .env`, set POSTGRES_PASSWORD), run `docker compose up --build -d`. Do not expose port 8000 publicly.
