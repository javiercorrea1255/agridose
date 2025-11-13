#!/bin/bash
set -e

echo "📦 Installing backend dependencies..."
cd backend
pip install -r requirements.txt --quiet
cd ..

echo "🔨 Building frontend for deployment..."
cd frontend
npm ci
npm run build
cd ..

echo "✅ Build completed! Backend dependencies installed + Frontend compiled."
