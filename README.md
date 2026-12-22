# Shopfront (3-Tier Cloud-Native Architecture)

Handmade ceramics & jewellery storefront refactored from a Rails/SQLite monolith into a **3-tier architecture** ready for the **CSC418 DevOps for Cloud Computing** terminal lab exam.

All original UI design, colors, typography, layouts, routes, and navigation are preserved unchanged.

## Directory Structure

```text
shopfront/
├── frontend/                   # Tier 1: Rails 8.1 Web UI (NO database; calls backend API)
│   ├── Dockerfile
│   ├── Gemfile
│   ├── package.json            # Bootstrap 5 + custom SCSS build
│   ├── lib/api_client.rb       # HTTP JSON client for backend API
│   └── app/views/              # Exact original ERB templates & styles
├── backend/                    # Tier 2: Rails 8.1 REST API (connects to PostgreSQL)
│   ├── Dockerfile
│   ├── Gemfile
│   ├── bin/docker-entrypoint   # Waits for Postgres, runs db:prepare & idempotent db:seed
│   ├── config/database.yml     # PostgreSQL config via env vars
│   ├── db/migrate/             # Database migrations (+ image_url column)
│   ├── db/seeds.rb             # Idempotent seed data (users, categories, 10 products w/ images)
│   └── public/images/products/ # 10 product photos served via /media/products/*
├── database/                   # Tier 3: PostgreSQL 16
│   ├── Dockerfile
│   └── init/01-init.sql
├── k8s/                        # Section C: Kubernetes manifests
├── .github/workflows/ci-cd.yml # Section B: GitHub Actions CI/CD workflow
├── selenium_tests/             # Section D: Python Selenium test suite
├── docker-compose.yml          # Section A: Multi-service setup
└── .env.example
```

## Seeded Accounts

| Role     | Email                         | Password      |
| -------- | ----------------------------- | ------------- |
| Admin    | `thisislaibaamir@gmail.com`   | `password123` |
| Customer | `amirlaiba546@gmail.com`      | `password123` |

## Section A — Docker & Docker Compose

```bash
# Build and start all 3 tiers on shopfront-net with persistent Postgres volume
docker compose up --build -d

# Check running containers and health status
docker compose ps
```

- **Frontend UI:** `http://localhost:3000`
- **Frontend → Backend Health Check:** `http://localhost:3000/health`
- **Backend API Health Check:** `http://localhost:3001/api/v1/health`
- **Catalog API:** `http://localhost:3001/api/v1/products`

Stop without deleting database data:

```bash
docker compose down
```

## Section B — CI/CD Pipeline (GitHub Actions)

Workflow file: `.github/workflows/ci-cd.yml` (triggers on `push` and `pull_request` to `main`/`master`).

Add these repository secrets in GitHub (**Settings → Secrets and variables → Actions**):
- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `KUBE_CONFIG` *(optional — base64-encoded kubeconfig for cluster rollout)*

## Section C — Kubernetes on Docker

1. Push the 3 images to Docker Hub:
   ```bash
   docker build -t YOUR_DOCKERHUB_USERNAME/shopfront-database:latest ./database
   docker build -t YOUR_DOCKERHUB_USERNAME/shopfront-backend:latest  ./backend
   docker build -t YOUR_DOCKERHUB_USERNAME/shopfront-frontend:latest ./frontend

   docker push YOUR_DOCKERHUB_USERNAME/shopfront-database:latest
   docker push YOUR_DOCKERHUB_USERNAME/shopfront-backend:latest
   docker push YOUR_DOCKERHUB_USERNAME/shopfront-frontend:latest
   ```
2. Replace `YOUR_DOCKERHUB_USERNAME` in `k8s/02-database.yaml`, `k8s/03-backend.yaml`, and `k8s/04-frontend.yaml`.
3. Apply manifests and verify:
   ```bash
   kubectl apply -f k8s/
   kubectl get pods
   kubectl get svc
   ```
4. Access the app at `http://localhost:30080` (NodePort `30080`), or via `kubectl port-forward svc/frontend 3000:3000`.

## Section D — Selenium Automated Testing

```bash
cd selenium_tests
pip install -r requirements.txt
pytest -v test_shopfront.py
```

Set `APP_URL` if testing Kubernetes (e.g., `set APP_URL=http://localhost:30080` on Windows PowerShell: `$env:APP_URL="http://localhost:30080"`).

## Notes on Product Images

- All 10 seeded products include local studio/stock JPEG images inside `backend/public/images/products/`.
- Images are served through the backend API and proxied cleanly by the frontend at `/media/products/<filename>`, so they work offline inside Docker Compose and Kubernetes with zero CORS or external hotlinking issues.
- Product images uploaded through the Admin Panel are saved to `/rails/storage/uploads` on the persistent `backend_uploads` volume (and `backend-uploads-pvc` in Kubernetes).
