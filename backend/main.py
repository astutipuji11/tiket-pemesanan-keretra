"""
Backend Passenger Management System (Plain Password)
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector
import os
from dotenv import load_dotenv
import logging

# Load environment variables
load_dotenv()

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize Flask app
app = Flask(__name__)
CORS(app)  # Enable CORS for Flutter web/mobile

# Database configuration
DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD', ''),
    'database': os.getenv('DB_NAME', 'passenger_db'),
    'port': int(os.getenv('DB_PORT', 3306))
}

def get_db_connection():
    """Create and return database connection"""
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        return conn
    except mysql.connector.Error as err:
        logger.error(f"Database connection error: {err}")
        return None

# ==================== API ROUTES ====================

@app.route('/')
def home():
    return jsonify({
        'message': 'Passenger Management API',
        'status': 'running',
        'endpoints': {
            'login': '/api/login (POST)',
            'passengers': '/api/passengers (GET, POST)',
            'passenger_detail': '/api/passengers/<id> (GET, PUT, DELETE)'
        }
    })

# ---------- AUTHENTICATION ----------
@app.route('/api/login', methods=['POST'])
def login():
    try:
        data = request.json
        username = data.get('username')
        password = data.get('password')
        
        if not username or not password:
            return jsonify({'error': 'Username dan password diperlukan'}), 400
        
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
        user = cursor.fetchone()
        
        # Bandingkan langsung password plain text
        if user and password == user['password']:
            cursor.close()
            conn.close()
            return jsonify({
                'success': True,
                'message': 'Login berhasil',
                'user': {
                    'id': user['id'],
                    'username': user['username']
                }
            })
        else:
            cursor.close()
            conn.close()
            return jsonify({
                'success': False,
                'error': 'Username atau password salah'
            }), 401
            
    except Exception as e:
        logger.error(f"Login error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

# ---------- PASSENGER CRUD ----------
@app.route('/api/passengers', methods=['GET'])
def get_passengers():
    try:
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM passengers ORDER BY created_at DESC")
        passengers = cursor.fetchall()
        cursor.close()
        conn.close()
        
        return jsonify({'success': True, 'count': len(passengers), 'passengers': passengers})
        
    except Exception as e:
        logger.error(f"Get passengers error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

@app.route('/api/passengers', methods=['POST'])
def add_passenger():
    try:
        data = request.json
        name = data.get('name')
        destination = data.get('destination')
        seat = data.get('seat')
        
        if not all([name, destination, seat]):
            return jsonify({'error': 'Semua field harus diisi'}), 400
        
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "INSERT INTO passengers (name, destination, seat) VALUES (%s, %s, %s)",
            (name, destination, seat)
        )
        conn.commit()
        passenger_id = cursor.lastrowid
        
        cursor.execute("SELECT * FROM passengers WHERE id = %s", (passenger_id,))
        new_passenger = cursor.fetchone()
        cursor.close()
        conn.close()
        
        return jsonify({'success': True, 'message': 'Penumpang berhasil ditambahkan', 'passenger': new_passenger}), 201
        
    except Exception as e:
        logger.error(f"Add passenger error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

@app.route('/api/passengers/<int:passenger_id>', methods=['GET'])
def get_passenger_detail(passenger_id):
    try:
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM passengers WHERE id = %s", (passenger_id,))
        passenger = cursor.fetchone()
        cursor.close()
        conn.close()
        
        if passenger:
            return jsonify({'success': True, 'passenger': passenger})
        else:
            return jsonify({'error': 'Penumpang tidak ditemukan'}), 404
            
    except Exception as e:
        logger.error(f"Get passenger detail error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

@app.route('/api/passengers/<int:passenger_id>', methods=['PUT'])
def update_passenger(passenger_id):
    try:
        data = request.json
        name = data.get('name')
        destination = data.get('destination')
        seat = data.get('seat')
        
        if not all([name, destination, seat]):
            return jsonify({'error': 'Semua field harus diisi'}), 400
        
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor(dictionary=True)
        cursor.execute(
            "UPDATE passengers SET name=%s, destination=%s, seat=%s WHERE id=%s",
            (name, destination, seat, passenger_id)
        )
        conn.commit()
        
        cursor.execute("SELECT * FROM passengers WHERE id=%s", (passenger_id,))
        updated_passenger = cursor.fetchone()
        cursor.close()
        conn.close()
        
        return jsonify({'success': True, 'message': 'Penumpang berhasil diperbarui', 'passenger': updated_passenger})
        
    except Exception as e:
        logger.error(f"Update passenger error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

@app.route('/api/passengers/<int:passenger_id>', methods=['DELETE'])
def delete_passenger(passenger_id):
    try:
        conn = get_db_connection()
        if not conn:
            return jsonify({'error': 'Database connection failed'}), 500
        
        cursor = conn.cursor()
        cursor.execute("DELETE FROM passengers WHERE id=%s", (passenger_id,))
        conn.commit()
        cursor.close()
        conn.close()
        
        return jsonify({'success': True, 'message': 'Penumpang berhasil dihapus'})
        
    except Exception as e:
        logger.error(f"Delete passenger error: {e}")
        return jsonify({'error': 'Internal server error'}), 500

# ==================== MAIN ====================
if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
