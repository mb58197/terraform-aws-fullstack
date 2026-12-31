import os
from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo import MongoClient
from pymongo.errors import PyMongoError

app = Flask(__name__)
CORS(app)

# Use environment variable from docker-compose.yaml or fallback to local/Atlas URI
MONGO_URI = os.environ.get("MONGO_URI", "mongodb://mongo:27017/")
client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=5000)
db = client["fullstack_db"]
collection = db["submissions"]

@app.route("/submit", methods=["POST"])
def submit_data():
    data = request.get_json(silent=True) or request.form
    name = data.get("name", "").strip()
    email = data.get("email", "").strip()

    if not name or not email:
        return jsonify({"error": "Both Name and Email are required."}), 400

    try:
        collection.insert_one({"name": name, "email": email})
        return jsonify({"message": "Data submitted successfully!"}), 201
    except PyMongoError as e:
        return jsonify({"error": f"Database error: {str(e)}"}), 500

@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "Backend running"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
