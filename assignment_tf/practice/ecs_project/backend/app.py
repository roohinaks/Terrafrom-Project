from flask import Flask, request, jsonify


app = Flask(__name__)

stored_data=[]

@app.route('/api/submit', methods=['POST'])
def submit():
    data = request.json
    name = data.get('name')
    phno = data.get('phno')
    address=data.get('address')
    stored_data.append({
        "name":name,
        "phno":phno,
        "address": address
    }) 
    # Process logic
    print(f"Received: {name}, {phno}, {address}")

    return jsonify({"message": f"Hello {name}, Payment received successfully...ORDER PLACED!!!"})
@app.route('/data', methods=['GET'])
def form_data():

    return jsonify(stored_data)

@app.route("/health")
def health():
    return "OK", 200

@app.route("/")
def home():
    return "Backend Running", 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000, debug=True)
