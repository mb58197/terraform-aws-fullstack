#!/bin/bash
exec > /var/log/user-data.log 2>&1
set -e

apt-get update -y
apt-get install -y python3 python3-pip python3-venv git curl

# Install Node.js 20
curl -fsSL https://nodesource.com | bash -
apt-get install -y nodejs

# Clone application repository
cd /opt
git clone ${repo_url} app
cd /opt/app

# Setup and start Flask Backend (Port 5000)
cd /opt/app/backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
export MONGO_URI="${mongo_uri}"
nohup python3 app.py > /var/log/flask.log 2>&1 &

# Setup and start Express Frontend (Port 3000)
cd /opt/app/frontend
npm install
export BACKEND_URL="http://localhost:5000"
nohup npm start > /var/log/express.log 2>&1 &
