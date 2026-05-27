# =========================
# FRONTEND BUILD STAGE
# =========================
FROM node:20 AS frontend-build

WORKDIR /app/frontend

COPY frontend/package*.json ./

RUN npm install

COPY frontend/ .

RUN npm run build


# =========================
# BACKEND STAGE
# =========================
FROM python:3.11-slim

WORKDIR /app

# System dependencies for geopandas/matplotlib
RUN apt-get update && apt-get install -y \
    gdal-bin \
    libgdal-dev \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Environment variables
ENV PYTHONUNBUFFERED=1

# Copy backend requirements first
COPY backend/requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Copy backend code
COPY backend/ ./backend/

# Copy frontend build into backend
COPY --from=frontend-build /app/frontend/dist ./backend/frontend_dist

# Expose port
EXPOSE 10000

# Start app
CMD ["uvicorn", "backend.main:app", "--host", "0.0.0.0", "--port", "10000"]