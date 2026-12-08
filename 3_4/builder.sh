#!/bin/sh

if [ "$#" -ne 2 ]; then
  echo "Usage: ./builder.sh <github-repo> <docker-image>"
  exit 1
fi

if [ -z "$DOCKER_USER" ] || [ -z "$DOCKER_PWD" ]; then
  echo "Error: DOCKER_USER and DOCKER_PWD environment variables must be set"
  exit 1
fi

GITHUB_REPO=$1
DOCKER_IMAGE=$2

# Clone the repository
echo "Cloning repository $GITHUB_REPO..."
git clone "https://github.com/$GITHUB_REPO.git"
if [ $? -ne 0 ]; then
  echo "Failed to clone repository"
  exit 1
fi

# Get the repository directory name
REPO_DIR=$(basename "$GITHUB_REPO")

# Change to the repository directory
cd "$REPO_DIR" || { echo "Failed to enter repository directory"; exit 1; }

# Verify Dockerfile exists
if [ ! -f Dockerfile ]; then
  echo "Error: Dockerfile not found in $REPO_DIR"
  exit 1
fi

# Build Docker image
echo "Building Docker image $DOCKER_IMAGE..."
docker build -t "$DOCKER_IMAGE" .
if [ $? -ne 0 ]; then
  echo "Failed to build Docker image"
  exit 1
fi

# Log in to Docker Hub
echo "Logging in to Docker Hub as $DOCKER_USER..."
echo "$DOCKER_PWD" | docker login -u "$DOCKER_USER" --password-stdin
if [ $? -ne 0 ]; then
  echo "Failed to log in to Docker Hub"
  exit 1
fi

# Publish to Docker Hub
echo "Publishing $DOCKER_IMAGE to Docker Hub..."
docker push "$DOCKER_IMAGE"
if [ $? -ne 0 ]; then
  echo "Failed to push Docker image"
  exit 1
fi

echo "Successfully built and published $DOCKER_IMAGE from $REPO_DIR"