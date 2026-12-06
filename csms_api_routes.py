from flask import Flask, request, jsonify
from datetime import date

app = Flask(__name__)

# Mock in-memory store aligned with CSMS database schema
credit_scores = {101: {"score_value": 765, "score_range": "Excellent", "score_date": "2026-12-01"}}
disputes = []

# 1. Authentication API
@app.route('/api/v1/auth/login', methods=['POST'])
def login():
    data = request.json
    username = data.get('username')
    role = data.get('role', 'Customer')
    return jsonify({
        "status": "success",
        "message": "Login successful",
        "user": {"username": username, "role": role},
        "token": "jwt-sample-token-csms-2026"
    }), 200

# 2. Fetch Customer Credit Score & History API
@app.route('/api/v1/customers/<int:customer_id>/credit-score', methods=['GET'])
def get_credit_score(customer_id):
    score_data = credit_scores.get(customer_id)
    if not score_data:
        return jsonify({"error": "Customer credit score not found"}), 404
    return jsonify({"customer_id": customer_id, **score_data}), 200

# 3. Submit Dispute API (Customer Role)
@app.route('/api/v1/disputes', methods=['POST'])
def raise_dispute():
    data = request.json
    new_dispute = {
        "dispute_id": len(disputes) + 1,
        "customer_id": data["customer_id"],
        "issue_description": data["issue_description"],
        "submission_date": str(date.today()),
        "dispute_status": "Pending"
    }
    disputes.append(new_dispute)
    return jsonify({"message": "Dispute submitted successfully", "dispute": new_dispute}), 201

# 4. Verify & Resolve Dispute API (Credit Analyst Role)
@app.route('/api/v1/disputes/<int:dispute_id>/resolve', methods=['PUT'])
def resolve_dispute(dispute_id):
    data = request.json
    for d in disputes:
        if d["dispute_id"] == dispute_id:
            d["dispute_status"] = data.get("dispute_status", "Resolved")
            return jsonify({"message": "Dispute status updated", "dispute": d}), 200
    return jsonify({"error": "Dispute not found"}), 404

if __name__ == '__main__':
    app.run(debug=True, port=5000)