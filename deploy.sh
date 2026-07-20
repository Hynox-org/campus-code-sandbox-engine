#!/bin/bash
set -e

echo "==========================================="
echo " Starting hynox-sandbox-engine Deployment  "
echo "==========================================="

# 1. Check if Docker is installed
if ! [ -x "$(command -v docker)" ]; then
  echo "Installing Docker..."
  curl -fsSL https://get.docker.com -o get-docker.sh
  sudo sh get-docker.sh
  rm get-docker.sh
  sudo usermod -aG docker $USER
  echo "Docker installed successfully. You may need to log out and log back in for group changes to take effect."
else
  echo "Docker is already installed."
fi

# 2. Check if Docker Compose is installed
if ! [ -x "$(command -v docker-compose)" ] && ! docker compose version >/dev/null 2>&1; then
  echo "Installing Docker Compose..."
  sudo apt-get update
  sudo apt-get install -y docker-compose-plugin
else
  echo "Docker Compose is already installed."
fi

# 3. Create .env file if it doesn't exist
if [ ! -f .env ]; then
  echo "Creating default .env file..."
  # Generate a random API key
  RANDOM_KEY=$(openssl rand -hex 24)
  cat <<EOT > .env
PORT=4000
SANDBOX_ENGINE_API_KEY=$RANDOM_KEY
EOT
  echo "Generated .env file with a secure SANDBOX_ENGINE_API_KEY."
  echo "Please note this key for connecting your frontend/Next.js application:"
  echo "SANDBOX_ENGINE_API_KEY=$RANDOM_KEY"
else
  echo ".env file already exists."
fi

# 4. Build the individual language sandbox images
echo "Building language sandbox images..."
sh build-images.sh

# 5. Start the sandbox engine server via Docker Compose
echo "Starting hynox-sandbox-engine server..."
docker compose up -d --build

echo "==========================================="
echo " Deployment Completed Successfully!        "
echo " Service is running on port: $(grep PORT .env | cut -d'=' -f2)"
echo " API Key: $(grep SANDBOX_ENGINE_API_KEY .env | cut -d'=' -f2)"
echo "==========================================="
